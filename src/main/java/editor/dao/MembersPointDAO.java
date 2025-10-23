package editor.dao;

import mybatis.service.FactoryService;
import org.apache.ibatis.session.SqlSession;
import java.util.HashMap;
import java.util.Map;

public class MembersPointDAO {

    public static int getPoint(String mbIdx) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            Integer p = ss.selectOne("members.getPoint", mbIdx);
            return p == null ? 0 : p;
        }
    }

    /** 보유 포인트 충분해야 1 리턴 (동시성 방어) */
    public static int deductPoint(String mbIdx, int amount) {
        Map<String, Object> map = new HashMap<>();
        map.put("mb_idx", mbIdx);
        map.put("amount", amount);
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int rows = ss.update("members.deductPoint", map);
            if (rows > 0) ss.commit(); else ss.rollback();
            return rows;
        }
    }

    public static int earnPoint(String mbIdx, int amount) {
        Map<String, Object> map = new HashMap<>();
        map.put("mb_idx", mbIdx);
        map.put("amount", amount);
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int rows = ss.update("members.earnPoint", map);
            if (rows > 0) ss.commit(); else ss.rollback();
            return rows;
        }
    }

    public static void insertPointHistory(String mbIdx, String type, int amount, String desc) {
        Map<String, Object> map = new HashMap<>();
        map.put("mb_idx", mbIdx);
        map.put("type", type);   // "SPEND" | "EARN" 등
        map.put("amount", amount);
        map.put("desc", desc);
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            ss.insert("members.insertPointHistory", map);
            ss.commit();
        }
    }
}