package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.CP_policyVO;
import org.apache.ibatis.session.SqlSession;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class CP_policyDAO {
    // 페이징 전체 조회
    public static List<CP_policyVO> selectAll(int startRow, int pageSize) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            Map<String, Integer> map = new HashMap<>();
            map.put("startRow", startRow);
            map.put("pageSize", pageSize);
            return
                    ss.selectList("coupon_policy.selectAllPaging", map);
        }
    }

    // 전체 개수
    public static int countAll() {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            return ss.selectOne("coupon_policy.countAll");
        }
    }

    // 정책 삽입 (vo.policy_id 가 useGeneratedKeys 로 채워짐)
    //useGeneratedKeys란 insert문 실행한 뒤 자동으로 생성된 키 를 받아오는것 주로 기본키에 사용함
    public static void insertPolicy(CP_policyVO vo) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.insert("coupon_policy.insert", vo);
            if (n > 0) {
                // useGeneratedKeys가 String 세터랑 안 맞으면 직접 조회해 세팅
                if (vo.getPolicy_id() == null || vo.getPolicy_id().isEmpty()) {
                    Long id = ss.selectOne("coupon_policy.selectLastId");
                    if (id != null) vo.setPolicy_id(String.valueOf(id));
                }
                ss.commit();
                System.out.println("dao:[InsertAction] inserted policy_id=" + vo.getPolicy_id());

            } else
                ss.rollback();
        }
    }

    // 정책 삭제 (배열)
    public static void deletePolicies(int[] ids) {
        if (ids == null || ids.length == 0) return;
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.delete("coupon_policy.deleteByIds", ids);
            if (n > 0)
                ss.commit();
            else
                ss.rollback();
        }
    }

    // 정책 수정
    public static void updatePolicy(CP_policyVO vo) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.update("coupon_policy.update", vo);
            if (n > 0)
                ss.commit();
            else
                ss.rollback();
        }
    }

    // 검색 + 페이징
    public static List<CP_policyVO> selectBySearch(Map<String, Object> param) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            return
                    ss.selectList("coupon_policy.selectBySearch", param);
        }
    }

    // 검색 총 개수
    public static int countBySearch(Map<String, Object> param) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            return
                    ss.selectOne("coupon_policy.countBySearch", param);
        }
    }

}
