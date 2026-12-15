// Run 4, stage 3: the workflow the runner starts after the freeze and the pilot.
// args: { sections: [...10 names of 3-sections.md "The ten pipelines"],
//         pilot: { section: 'E_Permissions', result: {done, left, changed, checked} },
//         budgets: { mend?: '…', break?: '…', remend?: '…' },   // from the pilot, optional
//         contractMore?: '…' }
// Agents at the worst case: contract 1; mends 9 (E's is the pilot's, outside);
// breaks 10; second mends 10; prove 1 and 2 of nine pipelines 18; D's three
// parts, two tiers 6; D's six stuck, two tiers 2; the older 75, two tiers 2.
// 58 here, 59 with the pilot.
export const meta = {
  name: 'run4-statements',
  description: 'Run 4, stage 3: each section through mend, break, mend again, prove; the contract; D in three parts with its six stuck; the older 75',
  phases: [{ title: 'Contract' }, { title: 'Mend' }, { title: 'Break' },
           { title: 'Mend again' }, { title: 'Prove 1' }, { title: 'Prove 2' },
           { title: 'D stuck' }, { title: 'Older' }],
}

const B = '/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-4/briefs'
const start = (f, s, more) =>
  `Your whole brief is ${B}/${f}: read it from top to bottom and do it.` +
  (s ? ` Section: ${s}.` : '') + (more ? ` ${more}` : '')
const R = { type: 'object', required: ['done', 'left'], properties: {
  done: { type: 'string' }, left: { type: 'array', items: { type: 'string' } },
  changed: { type: 'array', items: { type: 'string' } },
  checked: { type: 'array', items: { type: 'string' } } } }
const budgets = args.budgets || {}
const bud = k => budgets[k] ? `Your budget, set from the pilot: ${budgets[k]}.` : ''
const OPUS = { model: 'opus', effort: 'high', schema: R }

const contract = agent(start('3-contract.md', null, args.contractMore || ''),
  { label: 'contract', phase: 'Contract', ...OPUS })

// Tier 1 on sonnet, then tier 2 on opus for what is left. If tier 1 returns
// nothing, tier 2 takes every statement its report does not show proved.
async function ladder(brief, s, label, ph1 = 'Prove 1', ph2 = 'Prove 2') {
  await contract
  const p1 = await agent(start(brief, s, 'Tier 1.'),
    { label: `prove1:${label}`, phase: ph1, model: 'sonnet', effort: 'high', schema: R })
  const only = p1 ? (p1.left || []) : null
  if (only && only.length === 0) return { p1, p2: null }
  const what = only ? only.join(', ')
    : 'every statement of yours that tier 1 did not prove (tier 1 returned nothing: read its report if it exists, and Proofs/Ed3/)'
  const p2 = await agent(start(brief, s, `Tier 2. Only: ${what}.`),
    { label: `prove2:${label}`, phase: ph2, ...OPUS })
  return { p1, p2 }
}

async function stuckD() {
  await contract
  const t1 = await agent(start('3-D-stuck.md', 'D_Owners', 'Tier 1.'),
    { label: 'stuck1:D', phase: 'D stuck', model: 'opus', effort: 'max', schema: R })
  const only = t1 ? (t1.left || []) : null
  if (only && only.length === 0) return { t1, t2: null }
  const what = only ? only.join(', ') : 'every one of the six that tier 1 did not prove (tier 1 returned nothing)'
  const t2 = await agent(start('3-D-stuck.md', 'D_Owners', `Tier 2. Only: ${what}.`),
    { label: 'stuck2:D', phase: 'D stuck', model: 'fable', effort: 'high', schema: R })
  return { t1, t2 }
}

const pipes = pipeline(args.sections,
  // 1. mend (E's is the pilot's)
  s => (args.pilot && args.pilot.section === s)
    ? args.pilot.result
    : agent(start('3-section-mend.md', s, [args.mendNote || '', bud('mend')].join(' ').trim()),
        { label: `mend:${s}`, phase: 'Mend', ...OPUS }),
  // 2. break: only what changed, and new statements
  (m, s) => {
    if (!m) { log(`mend:${s} returned nothing; its break is skipped`); return { m: null, b: null } }
    const ch = m.changed || []
    if (!ch.length) return { m, b: { done: 'nothing changed', left: [], checked: [] } }
    return agent(start('3-section-break.md', s, `Read only: ${ch.join(', ')}. ${bud('break')}`),
      { label: `break:${s}`, phase: 'Break', model: 'fable', effort: 'high', schema: R })
      .then(b => ({ m, b }))
  },
  // 3. mend again: only for breaks checked in Lean, a fresh session
  (mb, s) => {
    const ck = (mb.b && mb.b.checked) || []
    if (!ck.length) return { ...mb, r: null }
    return agent(start('3-section-remend.md', s, `Breaks checked in Lean: ${ck.join(', ')}. ${bud('remend')}`),
      { label: `remend:${s}`, phase: 'Mend again', ...OPUS })
      .then(r => ({ ...mb, r }))
  },
  // 4. prove: D in three parts beside its six stuck; every other pipeline one ladder
  async (mbr, s) => {
    if (s === 'D_Owners') {
      const [parts, stuck] = await Promise.all([
        parallel([1, 2, 3].map(n => () => ladder('3-prove.md', `D_Owners, part ${n}`, `D${n}`))),
        stuckD()])
      return { s, ...mbr, prove: { parts, stuck } }
    }
    return { s, ...mbr, prove: await ladder('3-prove.md', s, s) }
  })

const older = ladder('3-older.md', null, 'older75', 'Older', 'Older')

const [sections, olderResult, contractResult] = await Promise.all([pipes, older, contract])
return { contract: contractResult, sections, older: olderResult }
