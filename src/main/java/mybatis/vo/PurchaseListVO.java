package mybatis.vo;

public class PurchaseListVO {
    private String or_idx,or_status, oi_pd_idx, or_date, oi_size, oi_label, oi_color, pd_name, pd_img_url, pd_brand_name, pd_price, or_total_price, oi_idx, oi_deli_status,
            oi_deli_num, oi_status, or_ar_idx, or_cp_idx, or_pay_method, or_pay_status;



    public String getOr_pay_status() {
        return or_pay_status;
    }

    public void setOr_pay_status(String or_pay_status) {
        this.or_pay_status = or_pay_status;
    }

    public String getOr_pay_method() {
        return or_pay_method;
    }

    public void setOr_pay_method(String or_pay_method) {
        this.or_pay_method = or_pay_method;
    }

    public String getOi_pd_idx() {
        return oi_pd_idx;
    }

    public void setOi_pd_idx(String oi_pd_idx) {
        this.oi_pd_idx = oi_pd_idx;
    }

    public String getOr_cp_idx() {
        return or_cp_idx;
    }

    public void setOr_cp_idx(String or_cp_idx) {
        this.or_cp_idx = or_cp_idx;
    }

    public String getOr_status() {
        return or_status;
    }

    public void setOr_status(String or_status) {
        this.or_status = or_status;
    }

    public String getOr_ar_idx() {
        return or_ar_idx;
    }

    public void setOr_ar_idx(String or_ar_idx) {
        this.or_ar_idx = or_ar_idx;
    }

    public String getOi_deli_status() {
        //배송상태
        return oi_deli_status;
    }

    public void setOi_deli_status(String oi_deli_status) {
        this.oi_deli_status = oi_deli_status;
    }

    public String getOi_deli_num() {
        //송장번호
        return oi_deli_num;
    }

    public void setOi_deli_num(String oi_deli_num) {
        this.oi_deli_num = oi_deli_num;
    }

    public String getOi_status() {
        //주문 상태
        return oi_status;
    }

    public void setOi_status(String oi_status) {
        this.oi_status = oi_status;
    }

    //용준 추가
    private String pd_idx;

    public String getPd_idx() {
        return pd_idx;
    }

    public void setPd_idx(String pd_idx) {
        this.pd_idx = pd_idx;
    }

    public String getOi_idx() {
        return oi_idx;
    }

    public void setOi_idx(String oi_idx) {
        this.oi_idx = oi_idx;
    }

    public String getOr_total_price() {
        return or_total_price;
    }

    public void setOr_total_price(String or_total_price) {
        this.or_total_price = or_total_price;
    }
    public String getOr_idx() {
        return or_idx;
    }

    public void setOr_idx(String or_idx) {
        this.or_idx = or_idx;
    }

    public String getOr_date() {
        return or_date;
    }

    public void setOr_date(String or_date) {
        this.or_date = or_date;
    }

    public String getOi_size() {
        return oi_size;
    }

    public void setOi_size(String oi_size) {
        this.oi_size = oi_size;
    }

    public String getOi_label() {
        return oi_label;
    }

    public void setOi_label(String oi_label) {
        this.oi_label = oi_label;
    }

    public String getOi_color() {
        return oi_color;
    }

    public void setOi_color(String oi_color) {
        this.oi_color = oi_color;
    }

    public String getPd_name() {
        return pd_name;
    }

    public void setPd_name(String pd_name) {
        this.pd_name = pd_name;
    }

    public String getPd_img_url() {
        return pd_img_url;
    }

    public void setPd_img_url(String pd_img_url) {
        this.pd_img_url = pd_img_url;
    }

    public String getPd_brand_name() {
        return pd_brand_name;
    }

    public void setPd_brand_name(String pd_brand_name) {
        this.pd_brand_name = pd_brand_name;
    }

    public String getPd_price() {
        return pd_price;
    }

    public void setPd_price(String pd_price) {
        this.pd_price = pd_price;
    }
}
