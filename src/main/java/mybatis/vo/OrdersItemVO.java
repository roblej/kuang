package mybatis.vo;

public class OrdersItemVO {
    private String oi_idx, oi_or_idx, oi_pd_idx, oi_size, oi_label, oi_color, oi_deli_status, oi_deli_num ,oi_status;
    private String oi_date;

    // orders 테이블에서 가져올 필드
    private String or_date;

    // products 테이블에서 가져올 필드
    private String pd_img_url;
    private String pd_price;
    private String pd_name;
    private String pd_brand_name;

    public String getOi_date() {
        return oi_date;
    }

    public String getOr_date() {
        return or_date;
    }

    public void setOr_date(String or_date) {
        this.or_date = or_date;
    }

    public String getPd_img_url() {
        return pd_img_url;
    }

    public void setPd_img_url(String pd_img_url) {
        this.pd_img_url = pd_img_url;
    }

    public String getPd_price() {
        return pd_price;
    }

    public void setPd_price(String pd_price) {
        this.pd_price = pd_price;
    }

    public String getPd_name() {
        return pd_name;
    }

    public void setPd_name(String pd_name) {
        this.pd_name = pd_name;
    }

    public String getPd_brand_name() {
        return pd_brand_name;
    }

    public void setPd_brand_name(String pd_brand_name) {
        this.pd_brand_name = pd_brand_name;
    }

    public void setOi_date(String oi_date) {
        this.oi_date = oi_date;
    }

    private ProductsVO productsVO;

    public ProductsVO getProductsVO() {
        return productsVO;
    }

    public void setProductsVO(ProductsVO productsVO) {
        this.productsVO = productsVO;
    }

    public String getOi_pd_idx() {
        return oi_pd_idx;
    }

    public void setOi_pd_idx(String oi_pd_idx) {
        this.oi_pd_idx = oi_pd_idx;
    }

    public String getOi_idx() {
        return oi_idx;
    }

    public void setOi_idx(String oi_idx) {
        this.oi_idx = oi_idx;
    }

    public String getOi_or_idx() {
        return oi_or_idx;
    }

    public void setOi_or_idx(String oi_or_idx) {
        this.oi_or_idx = oi_or_idx;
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

    public String getOi_deli_status() {
        return oi_deli_status;
    }

    public void setOi_deli_status(String oi_deli_status) {
        this.oi_deli_status = oi_deli_status;
    }

    public String getOi_deli_num() {
        return oi_deli_num;
    }

    public void setOi_deli_num(String oi_deli_num) {
        this.oi_deli_num = oi_deli_num;
    }

    public String getOi_status() {
        return oi_status;
    }

    public void setOi_status(String oi_status) {
        this.oi_status = oi_status;
    }


}
