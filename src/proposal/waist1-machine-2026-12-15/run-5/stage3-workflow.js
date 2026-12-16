export const meta = {
  name: 'run5-statements',
  description: 'Run 5, stage 3: each section through mend, break, mend again, prove (or the contract road); D in three parts; the stuck tier; the older 75',
  phases: [{ title: 'Pilot' }, { title: 'Mend' }, { title: 'Break' }, { title: 'Mend again' },
           { title: 'Neon list' }, { title: 'Prove 1' }, { title: 'Prove 2' },
           { title: 'Contract road' }, { title: 'Stuck' }, { title: 'Older' }],
}

const B = '/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-5/briefs'
const R5 = 'src/proposal/waist1-machine-2026-12-15/run-5'
const FROZEN = 'The frozen core is `Frozen: 28c5f962`, the first line of run-5/START.md.'
const start = (f, s, more) =>
  `Your whole brief is ${B}/${f}: read it from top to bottom and do it. ${FROZEN}` +
  (s ? ` ${s}.` : '') + (more ? ` ${more}` : '')
const R = { type: 'object', required: ['done', 'left'], properties: {
  done: { type: 'string' }, left: { type: 'array', items: { type: 'string' } },
  changed: { type: 'array', items: { type: 'string' } },
  checked: { type: 'array', items: { type: 'string' } } } }
const OPUS = { model: 'opus', effort: 'high', schema: R }

// The stuck statements the cause map (section 2, column "Tier") routes to a section's own prover.
const STUCK_HERE = {
  B_Judging: 'aTakenWriteIsWithinTheLimitInForce (route: cause-map.md section 2, row 1; never by decide on the history again)',
  E_Permissions: 'aNarrowingKeepsTheIdAndCapsWhatWasLent (cause-map.md section 2, row 8)',
  F_Identity: 'anOwnerCountsOnce, anActOnAPartOrThePolicyIsUnsigned, noRightReachesThePolicyOrAPersonsRecord (cause-map.md section 2, rows 9 to 11)',
  G_PartsReading: 'aVerdictNeverReadsThroughLayers (cause-map.md section 2, row 12)',
  H_Reactions: 'storedCodeWritesOnlyWhereItsCauseSat (cause-map.md section 2, row 13)',
  I_Beside: 'aHoldIsMadeOnlyByUploading, bytesAndAVaultEntryAreErasedByTheirPersonOrByT (cause-map.md section 2, rows 14, 15)',
  J_Limits: 'aSettingAboveTheCapIsKept (cause-map.md section 2, row 16)',
  'D_Owners, part 3': 'anIAmHereIsTakenWhileSheOwns (cause-map.md section 2, row 7)',
}
const STUCK_TIER = ['aStoredRuleCanOnlyRefuse', 'anOwnerActIsJudgedByTheStateItLeaves',
  'aRemovalBySilenceIsTaken', 'aWellMadeStateStaysWellMade', 'theOwnerStateSaysWhoOwns']
const stuckNote = keys => {
  const t = keys.map(k => STUCK_HERE[k]).filter(Boolean)
  return (t.length ? `Of the stuck, these are yours to prove (the cause map routes them to this prover): ${t.join('; ')}.` : '') +
    ` The stuck tier, not you, takes: ${STUCK_TIER.join(', ')}.`
}

// A full-road pipeline: sections is an array of 1 or 2 section names.
const name = secs => secs.length === 1 ? `Section: ${secs[0]}` :
  `Sections: ${secs.join(' and ')} (one pipeline: do each in turn, a report for each)`
const lab = secs => secs.map(s => s.split('_')[0]).join('+')

async function ladder(brief, s, label, keys, ph1, ph2) {
  const p1 = await agent(start(brief, s, `Tier 1. ${stuckNote(keys)}`),
    { label: `prove1:${label}`, phase: ph1, model: 'sonnet', effort: 'high', schema: R })
  const only = p1 ? (p1.left || []) : null
  if (only && only.length === 0) return { p1, p2: null }
  const what = only ? only.join(', ')
    : 'every statement of yours that tier 1 did not prove (tier 1 returned nothing: read its report if it exists)'
  const p2 = await agent(start(brief, s, `Tier 2. Only: ${what}.`),
    { label: `prove2:${label}`, phase: ph2, ...OPUS })
  return { p1, p2 }
}

async function textOf(secs, pilotResult) {
  const s = name(secs)
  const m = pilotResult || await agent(start('3-section-mend.md', s),
    { label: `mend:${lab(secs)}`, phase: 'Mend', ...OPUS })
  if (!m) { log(`mend:${lab(secs)} returned nothing; its break is skipped`); return { m: null, b: null, r: null, changed: [] } }
  const ch = m.changed || []
  let b = { done: 'nothing changed', left: [], checked: [] }
  if (ch.length) b = await agent(start('3-section-break.md', s, `Read only: ${ch.join(', ')}.`),
    { label: `break:${lab(secs)}`, phase: 'Break', model: 'fable', effort: 'high', schema: R })
  const ck = (b && b.checked) || []
  let r = null
  if (ck.length) r = await agent(start('3-section-remend.md', s, `Breaks checked in Lean: ${ck.join(', ')}.`),
    { label: `remend:${lab(secs)}`, phase: 'Mend again', ...OPUS })
  const changed = [...ch, ...((r && r.changed) || [])]
  return { m, b, r, changed: [...new Set(changed)] }
}

// The pilot: E's mend alone, first (rule 10). Contract road and the older 75 start beside it.
phase('Pilot')
const contractRoad = ladder('3-reprove.md', name(['C_StoredCode', 'S_DualSilence']), 'C+S',
  ['C_StoredCode', 'S_DualSilence'], 'Contract road', 'Contract road')
const older = ladder('3-older.md', null, 'older75', [], 'Older', 'Older')
const pilot = await agent(start('3-section-mend.md', name(['E_Permissions']),
  'You are the pilot: the first mend of the stage, started alone; the others start when you return.'),
  { label: 'mend:E (pilot)', phase: 'Pilot', ...OPUS })
log(`pilot returned: ${pilot ? (pilot.changed || []).length + ' changed' : 'nothing'}`)

const FULL = [['A_Record'], ['B_Judging'], ['E_Permissions'], ['F_Identity'], ['G_PartsReading'],
  ['H_Reactions', 'I_Beside'], ['J_Limits'], ['T_NonEscalation', 'U_NonInterference']]

const texts = {}
const chains = FULL.map(secs => {
  const t = textOf(secs, secs[0] === 'E_Permissions' ? pilot : null)
  texts[secs.join('+')] = t
  return t.then(x => ladder('3-prove.md', name(secs), lab(secs), secs, 'Prove 1', 'Prove 2')
    .then(p => ({ secs, ...x, prove: p })))
})

// D: whole for mend, break, mend again; then three parts and the stuck tier.
const dText = textOf(['D_Owners'], null)
texts['D_Owners'] = dText
const dChain = dText.then(async x => {
  const parts = await parallel([1, 2, 3].map(n => () =>
    ladder('3-prove.md', `Section: D_Owners, part ${n}`, `D${n}`, n === 3 ? ['D_Owners, part 3'] : [], 'Prove 1', 'Prove 2')))
  return { secs: ['D_Owners'], ...x, prove: parts }
})

const stuck = dText.then(async () => {
  const t1 = await agent(start('3-stuck.md', null, `Tier 1. Yours: ${STUCK_TIER.join(', ')} (cause-map.md section 2, rows 2 to 6; the contract's session of stage 1 stated the invariants of rows 4 and 6 in Reached.lean and did not prove them). Start and end with \`date\` (change 5).`),
    { label: 'stuck1', phase: 'Stuck', model: 'opus', effort: 'max', schema: R })
  const only = t1 ? (t1.left || []) : null
  if (only && only.length === 0) return { t1, t2: null }
  const what = only ? only.join(', ') : `every one of ${STUCK_TIER.join(', ')} that tier 1 did not prove (tier 1 returned nothing)`
  const t2 = await agent(start('3-stuck.md', null, `Tier 2. Only: ${what}.`),
    { label: 'stuck2', phase: 'Stuck', model: 'fable', effort: 'high', schema: R })
  return { t1, t2 }
})

// When every statement's text is settled, one small agent writes neon's list, so the runner starts neon beside the provers (change 5).
const neonList = Promise.all(Object.entries(texts).map(([k, p]) => p.then(x => [k, x.changed]))).then(all => {
  const lines = all.map(([k, ch]) => `- ${k}: ${ch.length ? ch.join(', ') : '(none changed)'}`).join('\n')
  return agent(`Write the file /mnt/data/projects/Softland/${R5}/neon-4-list.md with the Write tool, exactly this content and nothing else, then reply "written":\n\n# Neon's list, run 5 (written when every section's statements were past their last mend)\n\nThe statements whose text changed in stage 3, or are new, by pipeline, as each mender and second mender named them. Read these; read the rest of a file only as context.\n\n${lines}\n`,
    { label: 'neon-list', phase: 'Neon list', model: 'haiku', effort: 'low' })
})

const [sections, d, st, cs, ol, nl] = await Promise.all([Promise.all(chains), dChain, stuck, contractRoad, older, neonList])
return { pilot, sections, D: d, stuck: st, contractRoad: cs, older: ol, neonList: nl }
