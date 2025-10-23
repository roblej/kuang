package mybatis.vo;

public class OrdersVO {
    private String or_idx, or_mb_idx, or_cp_idx, or_ar_idx, or_status, or_options, or_delivery_status, or_pay_status, or_date, or_pay_method, or_total_price, or_point_used;
    private AddrVO[] a_list;

    public String getOr_point_used() {
        return or_point_used;
    }

    public void setOr_point_used(String or_point_used) {
        this.or_point_used = or_point_used;
    }

    public AddrVO[] getA_list() {
        return a_list;
    }

    public void setA_list(AddrVO[] a_list) {
        this.a_list = a_list;
    }

    public String getOr_idx() {
        return or_idx;
    }

    public void setOr_idx(String or_idx) {
        this.or_idx = or_idx;
    }

    public String getOr_mb_idx() {
        return or_mb_idx;
    }

    public void setOr_mb_idx(String or_mb_idx) {
        this.or_mb_idx = or_mb_idx;
    }

    public String getOr_cp_idx() {
        return or_cp_idx;
    }

    public void setOr_cp_idx(String or_cp_idx) {
        this.or_cp_idx = or_cp_idx;
    }

    public String getOr_ar_idx() {
        return or_ar_idx;
    }

    public void setOr_ar_idx(String or_ar_idx) {
        this.or_ar_idx = or_ar_idx;
    }

    public String getOr_status() {
        return or_status;
    }

    public void setOr_status(String or_status) {
        this.or_status = or_status;
    }

    public String getOr_options() {
        return or_options;
    }

    public void setOr_options(String or_options) {
        this.or_options = or_options;
    }

    public String getOr_delivery_status() {
        return or_delivery_status;
    }

    public void setOr_delivery_status(String or_delivery_status) {
        this.or_delivery_status = or_delivery_status;
    }

    public String getOr_pay_status() {
        return or_pay_status;
    }

    public void setOr_pay_status(String or_pay_status) {
        this.or_pay_status = or_pay_status;
    }

    public String getOr_date() {
        return or_date;
    }

    public void setOr_date(String or_date) {
        this.or_date = or_date;
    }

    public String getOr_pay_method() {
        return or_pay_method;
    }

    public void setOr_pay_method(String or_pay_method) {
        this.or_pay_method = or_pay_method;
    }

    public String getOr_total_price() {
        return or_total_price;
    }

    public void setOr_total_price(String or_total_price) {
        this.or_total_price = or_total_price;
    }
}
