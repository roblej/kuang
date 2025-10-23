// editor.dao.CategoryDAO
package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.CategoryVO;
import org.apache.ibatis.session.SqlSession;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class CategoryDAO {

    //상위, 하위 카테고리 가져옴
    public static List<CategoryVO> geAlltCT(){
        SqlSession ss = null; // finally 블록을 위해 null로 초기화
        List<CategoryVO> list = null;
        try {
            ss = FactoryService.getFactory().openSession();
//            System.out.println("CategoryDAO: SqlSession이 성공적으로 열림."); // 디버깅 라인
            list = ss.selectList("category.all");
            if (list != null && !list.isEmpty()) {
//                System.out.println("CategoryDAO: DB에서 원본 데이터 가져옴. 개수: " + list.size()); // 디버깅 라인
                for (CategoryVO vo : list) {
                    /*System.out.println("  DB 행: ct_upper=" + vo.getCt_upper() + ", ct_lower=" + vo.getCt_lower());*/
                }
            } else {
                /*System.out.println("CategoryDAO: DB Null"); // 디버깅 라인*/
            }
        } catch (Exception e) {
            /*System.err.println("CategoryDAO: DB error: " + e.getMessage());*/
            e.printStackTrace();
            // 적절하게 예외를 다시 던지거나 처리하는 것을 고려하세요
        } finally {
            if (ss != null) {
                ss.close();
                /*System.out.println("CategoryDAO: SqlSession이 닫힘."); // 디버깅 라인*/
            }
        }

        Map<String, CategoryVO> map = new LinkedHashMap<>();
        if (list != null) {
            for(CategoryVO vo : list){
                String upper = vo.getCt_upper();
                if(!map.containsKey(upper)){
                    CategoryVO uvo = new CategoryVO();
                    uvo.setCt_upper(upper);
                    map.put(upper, uvo);
                }
                if (vo.getCt_lower() != null && !vo.getCt_lower().isEmpty()) {
                    CategoryVO lvo = new CategoryVO();
                    lvo.setCt_lower(vo.getCt_lower());
                    map.get(upper).getLowerList().add(lvo);
                }
            }
        }
        /*System.out.println("CategoryDAO: 최종 처리된 카테고리 개수: " + map.size()); // 디버깅 라인*/
        return new ArrayList<>(map.values());
    }

    public static List<CategoryVO> getSubCategories(String parentCategory) {
        SqlSession ss = null;
        List<CategoryVO> subCategories = null;
        try {
            ss = FactoryService.getFactory().openSession();
            subCategories = ss.selectList("category.sub", parentCategory);
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return subCategories;
    }


}