package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.RecommVO;
import org.apache.ibatis.session.SqlSession;

import java.util.List;
import java.util.Map;

public class RecommDAO {

    // 특정 브랜드의 모든 답글 가져오기
    public static List<RecommVO> getRecommForBrand(Map<String, Object> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        List<RecommVO> list = ss.selectList("recomm.getRecommForBrand", map);
        ss.close();
        return list;
    }

    public static List<RecommVO> getRecommOneto(Map<String, Object> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        List<RecommVO> list = ss.selectList("recomm.getRecommOneto", map);
        ss.close();
        return list;
    }

    // 답글 추가
    public static int addRecomm(Map<String, Object> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int result = ss.insert("recomm.addRecomm", map);
        if (result > 0) {
            ss.commit();
        }
        ss.close();
        return result;
    }

    public static int updateRecomm(Map<String, Object> map) {
        SqlSession ss = null;
        int result = 0;
        try{
        ss = FactoryService.getFactory().openSession();
        result = ss.update("recomm.updateStatus", map);
        if (result > 0) {
            ss.commit();
        }else {
            ss.rollback();
        }
        }catch (Exception e){
            e.printStackTrace();
        }finally {
            ss.close();
        }
        return result;
    }
}
