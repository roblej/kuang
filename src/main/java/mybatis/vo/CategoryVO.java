package mybatis.vo;

import java.util.ArrayList;
import java.util.List;

public class CategoryVO {
    private String ct_lower, ct_upper;
    private List<CategoryVO> lowerList = new ArrayList<>();

    public CategoryVO() {
        // 생성자에서 lowerList를 반드시 초기화해야 합니다!
        this.lowerList = new ArrayList<>();
    }

    public List<CategoryVO> getLowerList() {
        return lowerList;
    }

    public void setLowerList(List<CategoryVO> lowerList) {
        this.lowerList = lowerList;
    }

    public String getCt_lower() {
        return ct_lower;
    }

    public void setCt_lower(String ct_lower) {
        this.ct_lower = ct_lower;
    }

    public String getCt_upper() {
        return ct_upper;
    }

    public void setCt_upper(String ct_upper) {
        this.ct_upper = ct_upper;
    }
}
