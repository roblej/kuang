package editor.action.admin;

import editor.action.Action;
import editor.dao.CP_policyDAO;
import editor.dao.CouponDAO;
import mybatis.vo.CP_policyVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class Admin_coupon_policyUpdateAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        try {
            CP_policyVO vo =new CP_policyVO();

            //수정할 고유정책번호
            vo.setPolicy_id(request.getParameter("policy_id"));

            //수정할 값들 미리 받아놓기
            vo.setP_name(request.getParameter("p_name"));
            vo.setP_type(request.getParameter("p_type"));
            vo.setP_discount_value(request.getParameter("p_discount_value"));
            vo.setP_min_price(request.getParameter("p_min_price"));
            vo.setP_text(request.getParameter("p_text"));
            vo.setP_target_type(request.getParameter("p_target_type"));


            String pStart = nzNull(request.getParameter("p_start_date"));
            String pEnd   = nzNull(request.getParameter("p_end_date"));
            String pVdays = nzNull(request.getParameter("p_valid_days")); // 유효기간(일)도 받아옴

            vo.setP_start_date(pStart);
            vo.setP_end_date(pEnd);
            vo.setP_valid_days(pVdays);

            // auto_condition
            String autoCond = nzNull(request.getParameter("p_auto_condition"));
            vo.setP_auto_condition(autoCond);

            // 3) 정책 업데이트
            CP_policyDAO.updatePolicy(vo);

            // 4)이미 발급된 미사용 쿠폰들의 만료일을 정책 기준으로 재계산/동기화
            int policyId = Integer.parseInt(vo.getPolicy_id());
            int synced  = CouponDAO.syncCouponsWithPolicy(policyId);

            // 5) 재계산 결과, 현시점 기준으로 만료된 미사용은 즉시 정리
            int deleted = CouponDAO.deleteNowExpiredForPolicy(policyId);


            //try랑 catch문 둘다 null로 반환하고 기존 return 없앰
            return null;
        }catch (Exception e) {
            e.printStackTrace(); // 오류 잡기
            return null;
        }

//        return null;//동기동기 비동기
    }
    //빈문자는 null로 변경하는 유팀 함수
    private String nzNull(String s) {
        return (s == null || s.trim().isEmpty()) ? null : s.trim();
    }
}
