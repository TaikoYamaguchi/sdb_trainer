import java.nio.file.Path;
import org.apache.lucene.index.SegmentInfos;
import org.apache.lucene.store.FSDirectory;
import org.elasticsearch.Version;

/** Read the same Lucene commit metadata the pinned ES node uses, before it opens HTTP. */
class CheckCluster {
    public static void main(String[] args) throws Exception {
        try (var directory = FSDirectory.open(Path.of(args[0]))) {
            var metadata = SegmentInfos.readLatestCommit(directory).getUserData();
            if (!"9.5.7".equals(Version.CURRENT.toString())
                    || !Integer.toString(Version.CURRENT.id()).equals(metadata.get("node_version"))) {
                throw new IllegalStateException("Elasticsearch data and binary must both be at the qualified release");
            }
            if (!"true".equals(metadata.get("cluster_uuid_committed"))
                    || !args[1].equals(metadata.get("cluster_uuid"))) {
                throw new IllegalStateException("Elasticsearch data belongs to a different cluster");
            }
        }
    }
}
