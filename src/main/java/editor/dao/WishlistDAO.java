
package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.WishVO;
import org.apache.ibatis.session.SqlSession;

import java.util.HashMap;
import java.util.Map;

public class WishlistDAO {

    /**
     * 특정 사용자가 특정 상품을 찜했는지 확인합니다.
     * @param mb_idx 사용자 ID
     * @param pd_idx 상품 ID
     * @return 찜한 경우 true, 그렇지 않으면 false
     */
    public static boolean isWished(String mb_idx, String pd_idx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        Map<String, String> map = new HashMap<>();
        map.put("wi_mb_idx", mb_idx);
        map.put("wi_pd_idx", pd_idx);
        int count = ss.selectOne("wish.isWished", map);
        ss.close();
        return count > 0;
    }

    /**
     * 찜 상태를 토글합니다. (추가/삭제)
     * @param mb_idx 사용자 ID
     * @param pd_idx 상품 ID
     * @return 작업 후의 찜 상태 (추가되었으면 true, 삭제되었으면 false)
     */
    public static boolean toggleWish(String mb_idx, String pd_idx) {
        // 먼저 현재 찜 상태를 확인합니다.
        boolean wished = isWished(mb_idx, pd_idx);

        SqlSession ss = FactoryService.getFactory().openSession(true); // auto-commit
        Map<String, String> map = new HashMap<>();
        map.put("wi_mb_idx", mb_idx);
        map.put("wi_pd_idx", pd_idx);

        if (wished) {
            // 이미 찜한 상태이므로, 삭제합니다.
            ss.delete("wish.deleteWish", map);
        } else {
            // 찜하지 않은 상태이므로, 추가합니다.
            ss.insert("wish.insertWish", map);
        }
        ss.close();

        // 현재 상태의 반대를 반환합니다.
        return !wished;
    }

    public static ToggleResult toggleWishAndUpdateCount(String mb_idx, String pd_idx) {
        // 수동 커밋 세션으로 열기 트랜잭션 하나로 묶음
        SqlSession ss = FactoryService.getFactory().openSession(false);
        try {
            Map<String, String> map = new HashMap<>();
            map.put("wi_mb_idx", mb_idx);
            map.put("wi_pd_idx", pd_idx);

            // 같은 세션으로 현재 찜 여부 조회 (중복 삽입 방지)
            int existed = ss.selectOne("wish.isWished", map);
            boolean alreadyWished = existed > 0;

            if (alreadyWished) {
                // 위시 삭제
                ss.delete("wish.deleteWish", map);
                // 상품 찜 수 -1
                ss.update("wish.decProductZzim", pd_idx);
            } else {
                // 위시 추가
                ss.insert("wish.insertWish", map);
                // 상품 찜 수 +1
                ss.update("wish.incProductZzim", pd_idx);
            }

            // 모두 성공하면 커밋
            ss.commit();

            // (선택) 최신 찜 수 조회해서 프런트에 내려주기
            Integer now = ss.selectOne("wish.getProductZzim", pd_idx);
            int nowCount = (now == null ? 0 : now);

            return new ToggleResult(!alreadyWished, nowCount);

        } catch (Exception e) {
            ss.rollback();
            throw e;
        } finally {
            ss.close();
        }
    }
    //    응답에 쓸거 dto여따가 만들어서 걍 써버림
    public static class ToggleResult {
        public final boolean wished;  // 토글 후 상태 (추가되면 true, 삭제되면 false)
        public final int wishCount;   // 현재 pd_zzim 값
        public ToggleResult(boolean wished, int wishCount) {
            this.wished = wished;
            this.wishCount = wishCount;
        }
    }
}
