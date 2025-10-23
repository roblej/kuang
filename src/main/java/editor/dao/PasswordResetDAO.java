package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.PasswordResetTokenVO;
import org.apache.ibatis.session.SqlSession;

import java.sql.Timestamp;
import java.util.HashMap;
import java.util.Map;

public class PasswordResetDAO {
    public static long insertToken(String mbIdx, String tokenHash, Timestamp expiresAt) {
        try (SqlSession ss = FactoryService.getFactory().openSession(true)) {
            Map<String, Object> p = new HashMap<>();
            // mapper 파라미터 키는 mapper.xml과 정확히 일치해야 합니다.
            // 관례상 DB 컬럼명과 맞춰 'token', 'expires_at'로 전달
            p.put("mb_idx", mbIdx);
            p.put("token", tokenHash);        // 해시 저장(원문 아님)
            p.put("expires_at", expiresAt);
            ss.insert("passwordReset.insertToken", p);

            // useGeneratedKeys=true, keyProperty="prt_id" 인 경우 MyBatis가
            // Map에 생성된 키를 넣어줍니다. 없으면 0L 반환.
            Number gen = (Number) p.get("prt_id");
            return gen != null ? gen.longValue() : 0L;
        }
    }

    public static PasswordResetTokenVO findValidToken(String tokenHash) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            Map<String, Object> p = new HashMap<>();
            p.put("token", tokenHash);
            return ss.selectOne("passwordReset.findValidToken", p);
        }
    }

    public static int markUsed(long prtId) {
        try (SqlSession ss = FactoryService.getFactory().openSession(true)) {
            return ss.update("passwordReset.markUsed", prtId);
        }
    }

    public static int invalidateOld(String mbIdx) {
        try (SqlSession ss = FactoryService.getFactory().openSession(true)) {
            return ss.update("passwordReset.invalidateOld", mbIdx);
        }
    }
}