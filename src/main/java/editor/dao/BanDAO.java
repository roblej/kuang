package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.BanVO;
import org.apache.ibatis.session.SqlSession;

public class BanDAO {

//   벤 추가 님벤이요
    public static int insertBan(BanVO vo) {
        SqlSession ss = FactoryService.getFactory().openSession(true);
        int result = 0;

        try {
            result = ss.insert("ban.insert", vo);
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            ss.close();
        }

        return result;
    }
}
