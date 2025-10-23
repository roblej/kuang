package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.PopularSearchVO;
import org.apache.ibatis.session.SqlSession;
import org.apache.ibatis.session.SqlSessionFactory;

import java.util.List;

public class PopularSearchDAO {

    public static List<PopularSearchVO> getPopularKeywords(int limit) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            return ss.selectList("search.getPopularKeywords", limit);
        } finally {
            ss.close();
        }
    }

    public static void upsertPopularKeyword(String keyword) {
        SqlSession ss = FactoryService.getFactory().openSession(true);
        try {
            ss.insert("search.upsertPopularKeyword", keyword);
        } finally {
            ss.close();
        }
    }
}
