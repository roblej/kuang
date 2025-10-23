package mybatis.vo;

import java.util.List;

public class ProductsVO {
    private String pd_idx, pd_name, pd_price, pd_ct_lower, pd_img_url, pd_zzim, pd_snapshot, pd_text, pd_brand_name, pd_date, ct_upper;
    private List<StockVO> stockList;
    //상품에 달린 댓글들을 담는 cm_list
    private CommVO[] cm_list;

    public String getCt_upper() {
        return ct_upper;
    }

    public void setCt_upper(String ct_upper) {
        this.ct_upper = ct_upper;
    }

    public String getPd_ct_lower() {
        return pd_ct_lower;
    }

    public void setPd_ct_lower(String pd_ct_lower) {
        this.pd_ct_lower = pd_ct_lower;
    }

    public String getPd_idx() {
        return pd_idx;
    }

    public void setPd_idx(String pd_idx) {
        this.pd_idx = pd_idx;
    }

    public String getPd_name() {
        return pd_name;
    }

    public void setPd_name(String pd_name) {
        this.pd_name = pd_name;
    }

    public String getPd_price() {
        return pd_price;
    }

    public void setPd_price(String pd_price) {
        this.pd_price = pd_price;
    }

    public String getPd_img_url() {
        return pd_img_url;
    }

    public void setPd_img_url(String pd_img_url) {
        this.pd_img_url = pd_img_url;
    }

    public String getPd_zzim() {
        return pd_zzim;
    }

    public void setPd_zzim(String pd_zzim) {
        this.pd_zzim = pd_zzim;
    }

    public String getPd_snapshot() {
        return pd_snapshot;
    }

    public void setPd_snapshot(String pd_snapshot) {
        this.pd_snapshot = pd_snapshot;
    }

    public String getPd_text() {
        return pd_text;
    }

    public void setPd_text(String pd_text) {
        this.pd_text = pd_text;
    }

    public String getPd_brand_name() {
        return pd_brand_name;
    }

    public void setPd_brand_name(String pd_brand_name) {
        this.pd_brand_name = pd_brand_name;
    }

    public String getPd_date() {
        return pd_date;
    }

    public void setPd_date(String pd_date) {
        this.pd_date = pd_date;
    }

    public CommVO[] getCm_list() {
        return cm_list;
    }

    public void setCm_list(CommVO[] cm_list) {
        this.cm_list = cm_list;
    }

    public List<StockVO> getStockList() {
        return stockList;
    }

    public void setStockList(List<StockVO> stockList) {
        this.stockList = stockList;
    }
}