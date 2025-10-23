package mybatis.vo;

public class CouponVO {
    private String cp_idx, cp_mb_idx, cp_code, cp_date, cp_status, cp_name, cp_sale, cp_content;
    private String cp_issued_date , cp_expire_date;//쿠폰 발급일 만료일 추가

    public String getCp_issued_date() {
        return cp_issued_date;
    }

    public void setCp_issued_date(String cp_issued_date) {
        this.cp_issued_date = cp_issued_date;
    }

    public String getCp_expire_date() {
        return cp_expire_date;
    }

    public void setCp_expire_date(String cp_expire_date) {
        this.cp_expire_date = cp_expire_date;
    }

    public String getCp_content() {
        return cp_content;
    }

    public void setCp_content(String cp_content) {
        this.cp_content = cp_content;
    }

    public String getCp_idx() {
        return cp_idx;
    }

    public void setCp_idx(String cp_idx) {
        this.cp_idx = cp_idx;
    }

    public String getCp_mb_idx() {
        return cp_mb_idx;
    }

    public void setCp_mb_idx(String cp_mb_idx) {
        this.cp_mb_idx = cp_mb_idx;
    }

    public String getCp_code() {
        return cp_code;
    }

    public void setCp_code(String cp_code) {
        this.cp_code = cp_code;
    }

    public String getCp_date() {
        return cp_date;
    }

    public void setCp_date(String cp_date) {
        this.cp_date = cp_date;
    }

    public String getCp_status() {
        return cp_status;
    }

    public void setCp_status(String cp_status) {
        this.cp_status = cp_status;
    }

    public String getCp_name() {
        return cp_name;
    }

    public void setCp_name(String cp_name) {
        this.cp_name = cp_name;
    }

    public String getCp_sale() {
        return cp_sale;
    }

    public void setCp_sale(String cp_sale) {
        this.cp_sale = cp_sale;
    }
}
