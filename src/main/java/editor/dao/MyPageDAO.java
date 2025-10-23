package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.*;
import org.apache.ibatis.session.SqlSession;

import java.io.StringReader;
import java.util.*;

public class MyPageDAO {

    public static List<PurchaseListVO> purchase_list(String mb_idx){
        List<PurchaseListVO> purchase_list = null;
        //구매내역 리스트
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            purchase_list = ss.selectList("orders.get_list", mb_idx);
            if (purchase_list != null) {
                return purchase_list;
            } else {
                //구매내역 없을 때
                return new ArrayList<PurchaseListVO>();
            }
        }
    }
    public static List<PurchaseListVO> purchase_list_period(Map<String, Object> map){
        //구매 내역 기간별 검색 시 사용되는 메소드
        List<PurchaseListVO> purchase_list = null;
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            purchase_list = ss.selectList("orders.get_list_by_period", map);
            if (purchase_list != null) {
                return purchase_list;
            } else {
                //주문 내역이 없을 때
                return new ArrayList<PurchaseListVO>();
            }
        }
    }


    public static void or_status_update(String or_idx){
        //주문 확정 시 주문/ 배송 상태 update
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            int cnt = ss.update("orders.order_status_update", or_idx);
            if (cnt > 0){
                ss.commit();
            }else {
                ss.rollback();
            }
        }
    }

    public static List<PurchaseListVO> orders_detail(String or_idx){
        //해당 주문의 주문 상품들
        List<PurchaseListVO> detail_list = null;
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            detail_list = ss.selectList("orders.orders_detail", or_idx);
            if (detail_list != null){
                return detail_list;
            }else {
                return new ArrayList<PurchaseListVO>();
            }
        }
    }
    public static AddrVO get_addr(String ar_idx){
        //해당 주문의 배송지
        AddrVO addrVO = null;
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            addrVO = ss.selectOne("orders.get_addr", ar_idx);
            return addrVO;
        }
    }
    public static MyCouponVO coupon_info(String cp_idx){
        //해당 주문에 적용한 쿠폰 정보
        MyCouponVO couponVO = null;
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            couponVO = ss.selectOne("coupon.coupon_info", cp_idx);
            if(couponVO != null){
                return couponVO;
            }else {
                return new MyCouponVO();
            }
        }
    }

    public static List<MyCouponVO> coupon_list(Map<String,Object> map){
        //My 쿠폰 목록 조회
        List<MyCouponVO> cp_list = null;
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            cp_list = ss.selectList("coupon.my_coupon", map);
            if (cp_list != null) {
                return cp_list;
            } else {
                //쿠폰 내역 없을 때
                return new ArrayList<MyCouponVO>();
            }
        }
    }
    public static List<WishListVO> wish_list(String mb_idx){
        List<WishListVO> wishlist = null;
        //찜 리스트
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            wishlist = ss.selectList("wish.getlist", mb_idx);
            if (wishlist != null) {

                return wishlist;
            } else {
                //찜 내역이 없을 때
                return new ArrayList<WishListVO>();
            }
        }
    }

    public static void delete_wish(String wi_idx){
        //zzim 삭제 메서드
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.update("wish.remove", wi_idx);
        if(cnt > 0)
            ss.commit();
        else
            ss.rollback();
        ss.close();
    }

    public static List<CommVO> review_list(String mb_idx){
        //회원의 리뷰 내역 불러오기
        List<CommVO> review_list = null;
        //리뷰내역 리스트
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            review_list = ss.selectList("comm.get_review", mb_idx);
            if (review_list != null) {
                return review_list;
            } else {
                //리뷰내역 없을 때
                return new ArrayList<CommVO>();
            }
        }
    }
    public static void write_review(String oi_pd_idx, String or_idx){
        //리뷰 작성 메소드
        Map<String, String> map = new HashMap<>();
        map.put("oi_pd_idx", oi_pd_idx);
        map.put("or_idx",or_idx);

        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.update("comm.write", map);
        if(cnt > 0){
            ss.commit();
        }else {
            ss.rollback();
        }
        ss.close();
    }
    public static void delete_review(String cm_idx){
        //My 리뷰 & 문의 내역 삭제
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.update("comm.delete", cm_idx);
        if(cnt > 0)
            ss.commit();
        else
            ss.rollback();
        ss.close();
    }

    public static MembersVO myLogin(String mb_idx){
        // 마이페이지 -> 로그인 정보

        MembersVO membersVO = null;
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            membersVO = ss.selectOne("members.login_information", mb_idx);
            if (membersVO != null) {
                return membersVO;
            } else {
                //로그인 회원 정보 없을 때? 오류
                return new MembersVO();
            }
        }
    }

    public static void update_info(String mb_idx, int type, String value) {
        //유저의 회원정보를 수정하는 메소드
        Map<String, Object> map = new HashMap<>();
        map.put("mb_idx", mb_idx); //유저 idx
        map.put("type", type);   // 0: 이메일, 3: 이름
        map.put("value", value); // 바꿀 값 (Action에서 넘겨받기)

        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.update("members.updateMem", map);
        if (cnt > 0) {
            ss.commit();
        } else {
            ss.rollback();
        }
        ss.close();
    }
    public static List<AddrVO> addr_list(String mb_idx){
        //유저의 주소록 목록
        List<AddrVO> addrlist = null;
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            addrlist = ss.selectList("addr.address_information", mb_idx);
            if (addrlist != null) {
                return addrlist;
            } else {
                //저장된 주소가 없을 때
                return new ArrayList<AddrVO>();
            }
        }
    }
    public static void delete_addr(String ar_idx){
        //유저의 주소록 삭제 메소드
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.update("addr.remove", ar_idx);
        if(cnt > 0){
            ss.commit();
        }
        else{
            ss.rollback();
        }
        ss.close();
    }

    public static int add_address(Map<String, Object> map){
        //새 주소 추가 메소드
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = 0;
        try {
            cnt = ss.insert("addr.add", map);
            if (cnt > 0) {
                ss.commit();
            } else {
                ss.rollback();
                map.put("ar_idx", null); //실패 시 null
            }
        } finally {
            ss.close();
        }
        return cnt;
    }

    public static void edit_address(Map<String, Object> map){
        //주소 수정
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int cnt = 0;
            cnt = ss.update("addr.editAddr", map);
            if (cnt > 0) {
                ss.commit();
            } else {
                ss.rollback();
            }
        }
    }

    public static void withDraw(String mb_idx){
        //회원 탈퇴
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.update("members.withdraw", mb_idx);
        if (cnt > 0) {
            ss.commit();
        } else {
            ss.rollback();
        }
        ss.close();
    }

    public static List<PurchaseListVO> poss_review(String mb_idx){
        //리뷰 작성이 가능한 구매목록
        List<PurchaseListVO> list = null;
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            list = ss.selectList("orders.poss_review", mb_idx);
            if (list != null)
                return list;
            else
                return new ArrayList<PurchaseListVO>();
        }
    }

    public static PurchaseListVO selectReviewTarget(String mbIdx, String oiIdx) {
        //내가 작성하려는 리뷰가 작성 가능한지 검증용 쿼리
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            Map<String, Object> map = new HashMap<>();
            map.put("mb_idx", mbIdx);
            map.put("oi_idx", oiIdx);
            return
                ss.selectOne("comm.selectReviewTarget", map);
        }
    }

    public static List<CommVO> my_QnA(String mb_idx){
        //내 문의 내역 불러오기 1
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            List<CommVO> qna_list = ss.selectList("comm.get_myQnA", mb_idx);
            if(qna_list != null){
                return qna_list;
            }else {
                return new ArrayList<CommVO>();
            }
        }
    }
    public static List<CommVO> my_QnA2(String mb_idx){
        //내 문의 내역 불러오기 2
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            List<CommVO> qna_list = ss.selectList("comm.get_myQnA2", mb_idx);
            if(qna_list != null){
                return qna_list;
            }else {
                return new ArrayList<CommVO>();
            }
        }
    }

    public static List<RecommVO> get_recomm(List<String> cmIdxlist){
        // 문의내역이 없으면 답변도 없으므로 빈 리스트 반환
        if(cmIdxlist == null || cmIdxlist.isEmpty()) {
            return new ArrayList<>();
        }
        // 각 문의내역 답변들 불러오기
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            Map<String, Object> param = new HashMap<>();
            param.put("cmIdxList", cmIdxlist);

            List<RecommVO> list = ss.selectList("recomm.get_recomm", param);
            return list != null ? list : new ArrayList<>();
        }
    }

    public static int edit_QnA(Map<String, Object> map){
        //문의 수정
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            int cnt = 0;
            cnt = ss.update("comm.edit_QnA", map);
            if (cnt > 0) {
                ss.commit();
            } else {
                ss.rollback();
            }
            return cnt;
        }
    }

    public static CommVO get_one_qna(String cm_idx){
        //수정할 문의 객체 넘겨주기
        CommVO vo = null;
        try (SqlSession ss = FactoryService.getFactory().openSession()){
            vo = ss.selectOne("comm.get_one", cm_idx);
            if(vo != null)
                return vo;
            else
                return new CommVO();
        }
    }

}
