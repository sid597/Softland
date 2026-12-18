package softland.deploy;

import com.rpl.rama.RocksDBOptionsBuilder;
import java.io.IOException;
import org.rocksdb.BlockBasedTableConfig;
import org.rocksdb.BloomFilter;
import org.rocksdb.Cache;
import org.rocksdb.IndexType;
import org.rocksdb.LRUCache;
import org.rocksdb.Options;
import org.rocksdb.RocksDB;
import org.rocksdb.WriteBufferManager;

/**
 * Rama RocksDBOptionsBuilder that preserves Rama 1.6.0's default two-level
 * partitioned index / bloom filter / block cache layout while adding a shared
 * WriteBufferManager across all PState RocksDB instances in the worker.
 *
 * Without a shared WriteBufferManager, each PState partition (480 in Store,
 * 224 in Auth on 32 tasks) defaults to an independent 64 MiB write buffer,
 * letting sustained large-act writes or put-back restores balloon worker native
 * RSS past 9 GiB. With a shared WriteBufferManager, memtables across all DBs in
 * the worker flush once their aggregate reaches the configured budget.
 *
 * Tunable via JVM system properties in worker.child.opts:
 *   -Dsoftland.rocksdb.block.cache.mb=256
 *   -Dsoftland.rocksdb.write.buffer.mb=256
 *   -Dsoftland.rocksdb.per.db.write.buffer.mb=16
 *   -Dsoftland.rocksdb.max.open.files=200
 */
public final class SoftlandRocksDBOptionsBuilder implements RocksDBOptionsBuilder {
  private static final long MB = 1024L * 1024L;

  private final BloomFilter bloomFilter;
  private final Cache blockCache;
  private final WriteBufferManager writeBufferManager;
  private final BlockBasedTableConfig tableConfig;
  private final long perDbWriteBufferBytes;
  private final int maxOpenFiles;
  private final int maxBackgroundJobs;

  static {
    RocksDB.loadLibrary();
  }

  private static long propLong(String key, long def) {
    String raw = System.getProperty(key);
    if (raw == null || raw.isEmpty()) {
      return def;
    }
    return Long.parseLong(raw.trim());
  }

  private static boolean propBool(String key, boolean def) {
    String raw = System.getProperty(key);
    if (raw == null || raw.isEmpty()) {
      return def;
    }
    return Boolean.parseBoolean(raw.trim());
  }

  public SoftlandRocksDBOptionsBuilder() {
    long blockCacheMb = propLong("softland.rocksdb.block.cache.mb", 256L);
    long writeBufferMb = propLong("softland.rocksdb.write.buffer.mb", 512L);
    long perDbMb = propLong("softland.rocksdb.per.db.write.buffer.mb", 16L);
    boolean allowStall = propBool("softland.rocksdb.allow.stall", false);
    this.maxOpenFiles = (int) propLong("softland.rocksdb.max.open.files", 200L);
    this.maxBackgroundJobs = (int) propLong("softland.rocksdb.max.background.jobs", 4L);
    this.perDbWriteBufferBytes = perDbMb * MB;

    // WriteBufferManager accounts memtable cost inside the shared LRUCache, so
    // size the LRUCache to blockCacheMb + writeBufferMb to keep blockCacheMb of
    // headroom for pinned index/filter and data blocks. allowStall defaults to
    // false so RocksDB triggers async memtable flushes at writeBufferMb without
    // stalling Rama's single-threaded task threads past the 10 s RPC timeout.
    this.bloomFilter = new BloomFilter(10.0, false);
    this.blockCache = new LRUCache((blockCacheMb + writeBufferMb) * MB);
    this.writeBufferManager = new WriteBufferManager(writeBufferMb * MB, this.blockCache, allowStall);

    this.tableConfig = new BlockBasedTableConfig()
        .setIndexType(IndexType.kTwoLevelIndexSearch)
        .setFilterPolicy(this.bloomFilter)
        .setPartitionFilters(true)
        .setMetadataBlockSize(4096L)
        .setCacheIndexAndFilterBlocksWithHighPriority(true)
        .setPinTopLevelIndexAndFilter(true)
        .setPinL0FilterAndIndexBlocksInCache(true)
        .setBlockCache(this.blockCache);
  }

  @Override
  public void setOptions(String pstateName, Options options) {
    options.setTableFormatConfig(this.tableConfig);
    options.setMaxOpenFiles(this.maxOpenFiles);
    options.setMaxBackgroundJobs(this.maxBackgroundJobs);
    options.setMaxLogFileSize(500L * 1024L);
    options.setKeepLogFileNum(2L);
    options.setAtomicFlush(false);
    options.setWriteBufferManager(this.writeBufferManager);
    options.setWriteBufferSize(this.perDbWriteBufferBytes);
    options.setMaxWriteBufferNumber(2);
  }

  @Override
  public void close() throws IOException {
    // Close WriteBufferManager before the Cache it references.
    this.writeBufferManager.close();
    this.bloomFilter.close();
    this.blockCache.close();
  }
}
