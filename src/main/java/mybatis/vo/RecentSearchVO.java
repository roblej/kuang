package mybatis.vo;

public class RecentSearchVO {
    private String rs_idx, rs_mb_idx, rs_content, rs_date;

    public String getRs_idx() {
        return rs_idx;
    }

    public void setRs_idx(String rs_idx) {
        this.rs_idx = rs_idx;
    }

    public String getMb_idx() {
        return rs_mb_idx;
    }

    public void setMb_idx(String mb_idx) {
        this.rs_mb_idx = mb_idx;
    }

    public String getRs_content() {
        return rs_content;
    }

    public void setRs_content(String rs_content) {
        this.rs_content = rs_content;
    }

    public String getRs_date() {
        return rs_date;
    }

    public void setRs_date(String rs_date) {
        this.rs_date = rs_date;
    }
}
