package mybatis.vo;

public class MemoVO {
    private String memo_idx, ad_idx, mb_idx, memo, memo_date;

    public String getMemo_idx() {
        return memo_idx;
    }

    public void setMemo_idx(String memo_idx) {
        this.memo_idx = memo_idx;
    }

    public String getAd_idx() {
        return ad_idx;
    }

    public void setAd_idx(String ad_idx) {
        this.ad_idx = ad_idx;
    }

    public String getMb_idx() {
        return mb_idx;
    }

    public void setMb_idx(String mb_idx) {
        this.mb_idx = mb_idx;
    }

    public String getMemo() {
        return memo;
    }

    public void setMemo(String memo) {
        this.memo = memo;
    }

    public String getMemo_date() {
        return memo_date;
    }

    public void setMemo_date(String memo_date) {
        this.memo_date = memo_date;
    }
}
