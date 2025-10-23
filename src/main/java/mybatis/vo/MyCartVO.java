package mybatis.vo;

import java.io.Serializable;

public class MyCartVO {
    private String cr_idx, pd_name, pd_idx, cr_label, cr_color, pd_brand_name, pd_img_url, st_stock;
    private int totalPrice, pd_price, cr_quantity;

    public int getCr_quantity() {
        return cr_quantity;
    }

    public void setCr_quantity(int cr_quantity) {
        this.cr_quantity = cr_quantity;
    }

    public String getCr_idx() {
        return cr_idx;
    }

    public void setCr_idx(String cr_idx) {
        this.cr_idx = cr_idx;
    }

    public String getPd_name() {
        return pd_name;
    }

    public void setPd_name(String pd_name) {
        this.pd_name = pd_name;
    }

    public String getPd_idx() {
        return pd_idx;
    }

    public void setPd_idx(String pd_idx) {
        this.pd_idx = pd_idx;
    }

    public String getCr_label() {
        return cr_label;
    }

    public void setCr_label(String cr_label) {
        this.cr_label = cr_label;
    }

    public String getCr_color() {
        return cr_color;
    }

    public void setCr_color(String cr_color) {
        this.cr_color = cr_color;
    }

    public String getPd_brand_name() {
        return pd_brand_name;
    }

    public void setPd_brand_name(String pd_brand_name) {
        this.pd_brand_name = pd_brand_name;
    }

    public String getPd_img_url() {
        return pd_img_url;
    }

    public void setPd_img_url(String pd_img_url) {
        this.pd_img_url = pd_img_url;
    }

    public String getSt_stock() {
        return st_stock;
    }

    public void setSt_stock(String st_stock) {
        this.st_stock = st_stock;
    }

    public int getTotalPrice() {
        return totalPrice;
    }

    public void setTotalPrice(int totalPrice) {
        this.totalPrice = totalPrice;
    }

    public int getPd_price() {
        return pd_price;
    }

    public void setPd_price(int pd_price) {
        this.pd_price = pd_price;
    }
}