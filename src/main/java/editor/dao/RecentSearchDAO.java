package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.RecentSearchVO;
import org.apache.ibatis.session.SqlSession;
import java.util.List;
public class RecentSearchDAO {



    public static List<RecentSearchVO> getRecentSearches(String userId) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            return ss.selectList("search.getRecentSearches", userId);
        } finally {
            ss.close();
        }
    }

    public static void addRecentSearch(RecentSearchVO vo) {
        SqlSession ss = FactoryService.getFactory().openSession(true);
        try {
            ss.insert("search.addRecentSearch", vo);
        } finally {
            ss.close();
        }
    }

    public static void clearRecentSearches(String userId) {
        SqlSession ss = FactoryService.getFactory().openSession(true);
        try {
            ss.delete("search.clearRecentSearches", userId);
        } finally {
            ss.close();
        }
    }
}
