package mybatis.vo;

public class CP_policyVO {
    private String policy_id, p_name, p_type,
            p_discount_value, p_min_price, p_text, p_target_type, p_start_date, p_end_date,p_auto_condition;

    private String p_valid_days;//만료일 넣을거


    public String getP_valid_days() {
        return p_valid_days;
    }

    public void setP_valid_days(String p_valid_days) {
        this.p_valid_days = p_valid_days;
    }

    public String getP_auto_condition() {
        return p_auto_condition;
    }

    public void setP_auto_condition(String p_auto_condition) {
        this.p_auto_condition = p_auto_condition;
    }

    public String getPolicy_id() {
        return policy_id;
    }

    public void setPolicy_id(String policy_id) {
        this.policy_id = policy_id;
    }

    public String getP_name() {
        return p_name;
    }

    public void setP_name(String p_name) {
        this.p_name = p_name;
    }

    public String getP_type() {
        return p_type;
    }

    public void setP_type(String p_type) {
        this.p_type = p_type;
    }

    public String getP_discount_value() {
        return p_discount_value;
    }

    public void setP_discount_value(String p_discount_value) {
        this.p_discount_value = p_discount_value;
    }

    public String getP_min_price() {
        return p_min_price;
    }

    public void setP_min_price(String p_min_price) {
        this.p_min_price = p_min_price;
    }

    public String getP_text() {
        return p_text;
    }

    public void setP_text(String p_text) {
        this.p_text = p_text;
    }

    public String getP_target_type() {
        return p_target_type;
    }

    public void setP_target_type(String p_target_type) {
        this.p_target_type = p_target_type;
    }

    public String getP_start_date() {
        return p_start_date;
    }

    public void setP_start_date(String p_start_date) {
        this.p_start_date = p_start_date;
    }

    public String getP_end_date() {
        return p_end_date;
    }

    public void setP_end_date(String p_end_date) {
        this.p_end_date = p_end_date;
    }
}
