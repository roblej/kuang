package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.CommExtVO;
import mybatis.vo.CommVO;
import mybatis.vo.CommWithProductVO;
import mybatis.vo.RecommVO;
import org.apache.ibatis.session.SqlSession;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class CommDAO {
    public static List<CommWithProductVO> getComm(Map<String, Object> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        System.out.println(map.toString());
        List<CommWithProductVO> list = ss.selectList("comm.getComm", map);
        ss.close();
        return list;
    }

    public static List<CommWithProductVO> getOneto(Map<String, Object> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        System.out.println(map.toString());
        List<CommWithProductVO> list = ss.selectList("comm.getOneto", map);
        ss.close();
        return list;
    }

    public static int addReply(Map<String, String> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int result = ss.insert("comm.addReply", map);
        if(result > 0) {
            ss.commit();
        }
        ss.close();
        return result;

    }

    public static int getTotalCount(Map<String, Object> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int result = ss.selectOne("comm.getTotalCount",map);
        ss.close();
        return result;
    }

    public static int OnetogetTotalCount(Map<String, Object> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int result = ss.selectOne("comm.OnetogetTotalCount",map);
        ss.close();
        return result;
    }


    // Overloaded version: getProductComm by pdIdx
    public static List<CommExtVO> getProductComm(String pdIdx,int i) {
        SqlSession ss = FactoryService.getFactory().openSession();
        Map<String, Object> params = new HashMap<>();
        params.put("pd_idx", pdIdx);
        params.put("cm_category", i);
        try {
            List<CommExtVO> commList = ss.selectList("comm.getProductComm", params);
            for(CommExtVO cvo : commList) {
                List<RecommVO> recommList = ss.selectList("recomm.getRecomms", cvo.getCm_idx());
                if(recommList != null && !recommList.isEmpty()) {
                    cvo.setRc_list(recommList.toArray(new RecommVO[0]));
                }
            }
            return commList;
        } finally {
            ss.close();
        }
    }

    //트랜잭션 한번에
    public static int writeWithPoint(java.util.Map<String,Object> map, boolean hasImage) {

        try (SqlSession ss = FactoryService.getFactory().openSession(false)) {

            //  안전빵으로 두개다 있는지..
            if (map.get("cm_member_idx") == null || map.get("cm_oi_idx") == null) {
                ss.rollback();
                return 0;
            }

            // 같은 회원이 같은 주문아이템(oi_idx)에 이미 작성했는지
            //즉 중복 리뷰 방지
            int dup = ss.selectOne("comm.existsReviewByMemberAndOi", map);
            if (dup > 0) {
                ss.rollback();
                return 0;
            }

            //리뷰 저장
            int ins = ss.insert("comm.writeWithOi", map);
            System.out.println("[CommDAO] ins=" + ins);
            //유효성 검사 하나 추가
            if (ins != 1){
                ss.rollback();
                return 0;
            }

            //포인트 지급 사진 유무에 따라 1000 or 500
            int delta = hasImage ? 1000 : 500;
            Map<String, Object> params = new HashMap<>();
            params.put("mbIdx",map.get("cm_member_idx"));
            params.put("delta", delta);

            int up = ss.update("members.addPoint", params);
            System.out.println("[CommDAO] upPoint=" + up + " (delta=" + delta + ")");

            //유효성 검사 추가
            if (up !=1){
                ss.rollback();
                return 0;
            }

            //주문상태 1로 변경
            int upOiStatus = ss.update("orders.update_oi_status", map);
            System.out.println("[CommDAO] upOiStatus=" + upOiStatus);

            if (upOiStatus < 0){
                ss.rollback();
                return 0;
            }

            //같은 주문의 모든 상품들(oi_status) 1이면 주문상태 1로 변경
            int upOrStatus = ss.update("orders.update_or_status", map);
            System.out.println("[CommDAO] upOrStatus=" + upOrStatus);
            // 조건 충족 못하면면 0, 업데이트되면 1  둘 다 허용
            if (upOrStatus < 0){
                ss.rollback();
                return 0;
            }

            //트랜잭션 결정 여부
            ss.commit();
            System.out.println("[CommDAO] COMMIT OK");

            return 1;
        } catch (
                Exception e) {
            return 0;
        }
    }

//    리뷰 수정 검증용
    public static Map<String,Object> getReviewOwn(String mbIdx, String cmIdx){
        try(SqlSession ss = FactoryService.getFactory().openSession()){
            Map<String,Object> p = new HashMap<>();
            p.put("mb_idx", mbIdx);
            p.put("cm_idx", cmIdx);
            return ss.selectOne("comm.getReviewOwn", p);
        }
    }

    //스타일리뷰 검증용
    public static Map<String,Object> getStyleReviewOwn(String mbIdx, String cmIdx){
        try(SqlSession ss = FactoryService.getFactory().openSession()){
            Map<String,Object> p = new HashMap<>();
            p.put("mb_idx", mbIdx);
            p.put("cm_idx", cmIdx);
            return ss.selectOne("comm.getStyleReviewOwn", p);
        }
    }

    //리뷰 수정
    public static int updateReviewOwn(Map<String,Object> map) {
        try (SqlSession ss = FactoryService.getFactory().openSession(false)) {
            System.out.println("[CommDAO] UPDATE map=" + map);
            int upd = ss.update("comm.updateReviewOwn", map);
            System.out.println("[CommDAO] upd=" + upd); // 1 나와야 정상
            if (upd < 1) {
                ss.rollback();
                return 0;
            }
            ss.commit();
            return 1;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // 스타일 목록 가져오기
    public static List<CommExtVO> getStyleList() {
        SqlSession ss = FactoryService.getFactory().openSession();
        List<CommExtVO> list = ss.selectList("comm.styleList");
        ss.close();
        return list;
    }

    public static int addQnA(CommVO vo) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int result = ss.insert("comm.addQnA", vo);
        if(result > 0) {
            ss.commit();
        }
        ss.close();
        return result;
    }

    public static int writeStyleWithPoint(Map<String,Object> map) {
        try (SqlSession ss = FactoryService.getFactory().openSession(false)) {

            // 필수값 점검
            if (map.get("cm_member_idx") == null || map.get("cm_oi_idx") == null || map.get("cm_products_idx") == null) {
                ss.rollback();
                return 0;
            }
            Object img = map.get("cm_img_url");
            if (img == null || String.valueOf(img).trim().isEmpty()) {
                ss.rollback();
                return 0;
            }

            // 서버 강제 값
            map.put("cm_visible", 1);
            map.put("cm_category", 5);
            map.put("cm_star", null);

            // 같은 회원이 같은 oi_idx에 "스타일 리뷰(카테고리5)" 이미 작성했는지 체크
            Integer dup = ss.selectOne("comm.existsStyleReviewByMemberAndOi", map);
            if (dup != null && dup > 0) {
                ss.rollback();
                return 0;
            }

            // 리뷰저장
            int ins = ss.insert("comm.writeStyleWithOi", map);
            if (ins != 1) {
                ss.rollback();
                return 0;
            }

            // 포인트 1000 고정
            Map<String, Object> params = new HashMap<>();
            params.put("mbIdx", map.get("cm_member_idx"));
            params.put("delta", 1000);
            int upPoint = ss.update("members.addPoint", params);
            if (upPoint != 1) {
                ss.rollback();
                return 0;
            }

            // 스타일 리뷰랑 주문 상태 업데이트도 함

            //주문상태 1로 변경
            int upOiStatus = ss.update("orders.update_oi_status", map);
                if (upOiStatus < 0) {
                    ss.rollback();
                    return 0;
                }
                //전부 oi_Status가 1일때 or_status 1로 변경하는거
            int upOrStatus = ss.update("orders.update_or_status", map);
                if (upOrStatus < 0) {
                    ss.rollback();
                    return 0;
                }


            ss.commit();
            return 1;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /**
     * 스타일 리뷰 수정 (별점 없음, 공개/카테고리 강제)
     * 요구 파라미터:
     *   - mb_idx, cm_idx, cm_img_url(최소 1장), cm_content(선택)
     */
    public static int updateStyleOwn(Map<String,Object> map) {
        try (SqlSession ss = FactoryService.getFactory().openSession(false)) {
            // 필수
            if (map.get("mb_idx") == null || map.get("cm_idx") == null) {
                ss.rollback();
                return 0;
            }
            Object img = map.get("cm_img_url");
            if (img == null || String.valueOf(img).trim().isEmpty()) {
                ss.rollback();
                return 0;
            }

            // 강제
            map.put("cm_visible", 1);
            map.put("cm_category", 5);

            int upd = ss.update("comm.updateStyleOwn", map);
            if (upd < 1) {
                ss.rollback();
                return 0;
            }
            ss.commit();
            return 1;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public static int oneadd(String cm_member_idx, String cm_products_idx, String cm_img_url, String cm_content, String cm_oi_idx, String cm_category){
        int cnt = 0;
        SqlSession ss = FactoryService.getFactory().openSession();
        try{
            Map<String, Object> map = new HashMap<>();
            map.put("cm_member_idx", cm_member_idx);
            map.put("cm_products_idx", cm_products_idx);
            map.put("cm_img_url", cm_img_url);
            map.put("cm_content", cm_content);
            map.put("cm_oi_idx", cm_oi_idx);
            // JSP에서 받은 cm_category 값을 추가
            map.put("cm_category", cm_category);

            cnt = ss.insert("comm.oneto", map);

            ss.commit();
        } catch (Exception e) {
            ss.rollback();
            e.printStackTrace();
        } finally {
            ss.close();
        }
        return cnt;
    }
}
