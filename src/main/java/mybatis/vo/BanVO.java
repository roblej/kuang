package mybatis.vo;

public class BanVO {
    private String ban_idx, mb_idx, ban_reason, ban_start, ban_end, ban_created;

    public String getBan_idx() {
        return ban_idx;
    }

    public void setBan_idx(String ban_idx) {
        this.ban_idx = ban_idx;
    }

    public String getMb_idx() {
        return mb_idx;
    }

    public void setMb_idx(String mb_idx) {
        this.mb_idx = mb_idx;
    }

    public String getBan_reason() {
        return ban_reason;
    }

    public void setBan_reason(String ban_reason) {
        this.ban_reason = ban_reason;
    }

    public String getBan_start() {
        return ban_start;
    }

    public void setBan_start(String ban_start) {
        this.ban_start = ban_start;
    }

    public String getBan_end() {
        return ban_end;
    }

    public void setBan_end(String ban_end) {
        this.ban_end = ban_end;
    }

    public String getBan_created() {
        return ban_created;
    }

    public void setBan_created(String ban_created) {
        this.ban_created = ban_created;
    }
}
