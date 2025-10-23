package editor.dao;

import mybatis.service.FactoryService;
import org.apache.ibatis.session.SqlSession;

import java.util.HashMap;
import java.util.Map;

public class WishDAO {
    public static int Wish(String wi_pd_idx, String wi_mb_idx) {
        Map<String, Object> map = new HashMap<>();
        map.put("wi_pd_idx", wi_pd_idx);
        map.put("wi_mb_idx", wi_mb_idx);
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = 0;
        int wish = ss.selectOne("wish.selectWish", map);
        if(wish==0){
            cnt = ss.insert("wish.insertWish", map);
            if(cnt>0){
                ss.commit();
                System.out.println("추가됨");
            }else {
                ss.rollback();
            }
        }else {
            cnt = ss.delete("wish.deleteWish", map);
            if(cnt>0){
                System.out.println("삭제됨");
                ss.commit();
            }else  {
                ss.rollback();
            }
        }
        ss.close();

        return cnt;
    }
}
