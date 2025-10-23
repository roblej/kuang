package mybatis.vo;

import java.util.List;

public class CommVO {
    private String cm_idx, cm_member_idx, cm_products_idx, cm_star, cm_img_url, cm_date, cm_content, cm_edit, cm_visible, cm_oi_idx;
    private List<RecommVO> answers;

    public List<RecommVO> getAnswers() {
        return answers;
    }

    public void setAnswers(List<RecommVO> answers) {
        this.answers = answers;
    }

    private String pd_idx, pd_name, pd_img_url, pd_brand_name;//용준: 이거 일단 넣어봄
    private Integer cm_category;//분기 체크

    public Integer getCm_category() {
        return cm_category;
    }

    public void setCm_category(Integer cm_category) {
        this.cm_category = cm_category;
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

    public String getCm_oi_idx() {
        return cm_oi_idx;
    }

    public void setCm_oi_idx(String cm_oi_idx) {
        this.cm_oi_idx = cm_oi_idx;
    }

    //댓글에 달린 대댓글을 담는 리스트 rc_list
    private RecommVO[] rc_list;

    public String getCm_idx() {
        return cm_idx;
    }

    public void setCm_idx(String cm_idx) {
        this.cm_idx = cm_idx;
    }

    public String getCm_member_idx() {
        return cm_member_idx;
    }

    public void setCm_member_idx(String cm_member_idx) {
        this.cm_member_idx = cm_member_idx;
    }

    public String getCm_products_idx() {
        return cm_products_idx;
    }

    public void setCm_products_idx(String cm_products_idx) {
        this.cm_products_idx = cm_products_idx;
    }

    public String getCm_star() {
        return cm_star;
    }

    public void setCm_star(String cm_star) {
        this.cm_star = cm_star;
    }

    public String getCm_img_url() {
        return cm_img_url;
    }

    public void setCm_img_url(String cm_img_url) {
        this.cm_img_url = cm_img_url;
    }

    public String getCm_date() {
        return cm_date;
    }

    public void setCm_date(String cm_date) {
        this.cm_date = cm_date;
    }

    public String getCm_content() {
        return cm_content;
    }

    public void setCm_content(String cm_content) {
        this.cm_content = cm_content;
    }

    public String getCm_edit() {
        return cm_edit;
    }

    public void setCm_edit(String cm_edit) {
        this.cm_edit = cm_edit;
    }

    public String getCm_visible() {
        return cm_visible;
    }

    public void setCm_visible(String cm_visible) {
        this.cm_visible = cm_visible;
    }

    public RecommVO[] getRc_list() {
        return rc_list;
    }

    public void setRc_list(RecommVO[] rc_list) {
        this.rc_list = rc_list;
    }
}
