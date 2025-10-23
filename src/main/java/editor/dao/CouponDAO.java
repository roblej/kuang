package editor.dao;

import mybatis.service.FactoryService;

import mybatis.vo.CouponVO;
import mybatis.vo.MyCouponVO;
import mybatis.vo.WishListVO;
import org.apache.ibatis.session.SqlSession;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

//쿠폰 목록 가져오기
public class CouponDAO {
    public static List<CouponVO> getCoupon(){
        SqlSession ss= FactoryService.getFactory().openSession();
        List<CouponVO> list = ss.selectList("coupon.get_coupon");
        ss.close();
        return list;
    }

    // 정책 저장 직후 ALL/등급 정책을 기존 대상자에게 일괄 발급
    public static int issueImmediate(long policyId) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            Map<String, Object> map = new HashMap<>();
            map.put("policyId", policyId);
            int n = ss.insert("coupon.issueImmediate", map);
//            if (n > 0) 이것도 xml에서 not exist처리 했으니 0건일때도 커밋되게 함
            ss.commit();
            return n;
        }
    }

    // 회원가입 시 가입자 한 명에게 발급
    public static int issueOnSignup(long mbIdx) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            Map<String, Object> map = new HashMap<>();
            map.put("mbIdx", mbIdx);
            int n = ss.insert("coupon.issueOnSignup", map);
            if (n > 0)
                ss.commit();
            return n;
        }
    }

    // 생일(스케줄러) 당일 생일자 전체 발급
    public static int issueOnBirthday() {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.insert("coupon.issueOnBirthday");
            if (n > 0)
                ss.commit();
            return n;
        }
    }

    // 등급업 시 승급된 회원 한 명에게 발급
    public static int issueOnRankUp(long mbIdx, int newRank) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            Map<String, Object> map = new HashMap<>();
            map.put("mbIdx", mbIdx);
            map.put("newRank", newRank);
            int n = ss.insert("coupon.issueOnRankUp", map);
//            if (n > 0)
            //xml에서 not exist걸어둬서 0건도 가능
            //성공일때만 커밋이 아니라 0건이어도 커밋되게 할거임
            ss.commit();
            return n;
        }
    }

    //장책이 바뀌고 나서 그 기간 지난 쿠폰들 지워버리는 쿼리
    public static int syncCouponsWithPolicy(int policyId) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.update("coupon.syncCouponsWithPolicy", policyId);
            ss.commit();
            return n;
        }
    }

    // 만료 처리 (스케줄러)
    //정책기간이 지나거나 유효기간이 끝나면 지워버리는 쿼리
    public static int deleteExpiredUnused() {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.delete("coupon.deleteExpiredUnused");
            if (n > 0)
                ss.commit();
            else
                ss.rollback();
            return n;
        }
    }
    //쿠폰정책에서 삭제했을때 사용자에게 뿌려진 쿠폰도 삭제
    public static int deleteByPolicyIds(int[] policyIds) {
        if (policyIds == null || policyIds.length == 0) return 0;
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.delete("coupon.deleteByPolicyIds", policyIds);
            if (n > 0)
                ss.commit();
            else
                ss.rollback();
            return n;
        }
    }

    // 정책 수정 후: 지금 시점 기준 만료된 미사용 정리
    public static int deleteNowExpiredForPolicy(int policyId) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.delete("coupon.deleteNowExpiredForPolicy", policyId);
            ss.commit();
            return n;
        }
    }

    public static List<MyCouponVO> myCouponList(String mb_idx){
        List<MyCouponVO> myCoponList = null;
        //찜 리스트
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            myCoponList = ss.selectList("coupon.myCouponList", mb_idx);
            ss.close();
            if (myCoponList != null) {
                return myCoponList;
            } else {
                //구매내역 없을 때
                return new ArrayList<>();
            }
        }
    }
    /** 사용 처리: 성공 1, 실패 0 */
    public static int markUsed(String cpIdx, String mbIdx, String orderId) {
        try (SqlSession sql = FactoryService.getFactory().openSession(true)) {
            Map<String, Object> p = new HashMap<>();
            p.put("cp_idx", cpIdx);
            p.put("mb_idx", mbIdx);
            p.put("order_id", orderId);
            return sql.update("coupon.markUsed", p);
        }
    }

    /** 트랜잭션 외부에서 열어둔 SqlSession을 쓰고 싶다면 이 오버로드 사용 */
    public static int markUsed(String cpIdx, String mbIdx) {
        try (SqlSession ss = FactoryService.getFactory().openSession(true)) { // auto-commit
            Map<String,Object> p = new HashMap<>();
            p.put("cp_idx", cpIdx);
            p.put("mb_idx", mbIdx);
            return ss.update("coupon.markUsed", p);
        }
    }

    /**
     * 보유쿠폰 인스턴스(mc_idx)를 '사용됨(cp_status=1)' 으로 업데이트
     * - 소유자 검증: cp_mb_idx = {mb_idx}
     * - 현재 상태: cp_status = 0 (미사용) 인 경우에만 갱신
     * - 사용 주문번호도 기록
     * @return 1 이면 정상 업데이트 / 0 이면 미갱신(이미 사용, 소유자 불일치 등)
     */
    public static int markUsedByMemberCoupon(String mcIdx, String mbIdx, String orderId) {
        try (SqlSession ss = FactoryService.getFactory().openSession(true)) {
            java.util.Map<String,Object> p = new java.util.HashMap<>();
            p.put("mc_idx", mcIdx);
            p.put("mb_idx", mbIdx);
            p.put("order_id", orderId);
            return ss.update("coupon.markUsedByMemberCoupon", p);
        }
    }
}
