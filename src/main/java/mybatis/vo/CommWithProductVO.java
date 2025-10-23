package mybatis.vo;

// JOIN 결과를 담기 위한 새로운 VO(dto)
public class CommWithProductVO {

    // 기존 CommVO의 필드들
    private String cm_idx;
    private String cm_content;
    private String cm_date;
    private String cm_products_idx;
    private String cm_img_url;


    private String mb_name;
    private String cm_star;
    private String cm_ip;

    // ProductsVO에서 가져올 필드들
    private String pd_name;
    private String pd_brand_name;
    private String cm_category; // 카테고리 필드 추가

    // Getters and Setters
    public String getCm_img_url() {
        return cm_img_url;
    }

    public void setCm_img_url(String cm_img_url) {
        this.cm_img_url = cm_img_url;
    }
    public String getCm_category() {
        return cm_category;
    }

    public void setCm_category(String cm_category) {
        this.cm_category = cm_category;
    }
    public String getCm_idx() {
        return cm_idx;
    }

    public void setCm_idx(String cm_idx) {
        this.cm_idx = cm_idx;
    }

    public String getCm_content() {
        return cm_content;
    }

    public void setCm_content(String cm_content) {
        this.cm_content = cm_content;
    }

    public String getCm_date() {
        return cm_date;
    }

    public void setCm_date(String cm_date) {
        this.cm_date = cm_date;
    }

    public String getCm_products_idx() {
        return cm_products_idx;
    }

    public void setCm_products_idx(String cm_products_idx) {
        this.cm_products_idx = cm_products_idx;
    }

    public String getMb_name() {
        return mb_name;
    }

    public void setM_id(String mb_name) {
        this.mb_name = mb_name;
    }

    public String getCm_star() {
        return cm_star;
    }

    public void setCm_star(String cm_star) {
        this.cm_star = cm_star;
    }

    public String getCm_ip() {
        return cm_ip;
    }

    public void setCm_ip(String cm_ip) {
        this.cm_ip = cm_ip;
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
}
