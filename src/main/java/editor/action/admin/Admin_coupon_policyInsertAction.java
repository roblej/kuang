package editor.action.admin;

import editor.action.Action;
import editor.dao.CP_policyDAO;
import editor.dao.CouponDAO;
import mybatis.vo.CP_policyVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class Admin_coupon_policyInsertAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        try {
            request.setCharacterEncoding("UTF-8");

            CP_policyVO vo = new CP_policyVO();
            vo.setP_name(request.getParameter("p_name"));
            vo.setP_type(request.getParameter("p_type"));
            vo.setP_discount_value(request.getParameter("p_discount_value"));
            vo.setP_min_price(request.getParameter("p_min_price"));
            vo.setP_text(request.getParameter("p_text"));
            vo.setP_target_type(request.getParameter("p_target_type"));
            vo.setP_start_date(request.getParameter("p_start_date")); // "" 허용
            vo.setP_end_date(request.getParameter("p_end_date"));     // "" 허용
            vo.setP_auto_condition(request.getParameter("p_auto_condition"));
            vo.setP_valid_days(request.getParameter("p_valid_days")); // "" 허용

            // 저장 (policy_id 세팅됨)
            CP_policyDAO.insertPolicy(vo);

            // 즉시발급: ALL/등급만
            String cond = vo.getP_auto_condition();
            if (cond != null && (cond.equals("all") || cond.startsWith("rank_"))) {
                String pidStr = vo.getPolicy_id();
                if (pidStr != null && !pidStr.isEmpty()) {
                    long policyId = Long.parseLong(pidStr);
                    CouponDAO.issueImmediate(policyId);
                }
            }

            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().print("{\"ok\":true,\"policyId\":\""+ vo.getPolicy_id() +"\"}");
            return "";
        } catch (Exception e) {
            e.printStackTrace();
            try {
                response.setStatus(500);
                response.getWriter().print("{\"ok\":false}");
            } catch (Exception ignore) {}

            return "";
        }
    }
}
