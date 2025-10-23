package editor.action.admin;

import editor.action.Action;
import editor.dao.CP_policyDAO;
import editor.dao.CouponDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.Arrays;

public class Admin_coupon_policyDeleteAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        try {
            String[] arr = request.getParameterValues("policyIds");
            if (arr == null || arr.length == 0) return "";

            int[] ids = new int[arr.length];
            for (int i=0;i<arr.length;i++) ids[i] = Integer.parseInt(arr[i]);

            // 1) 먼저 회원 쿠폰 삭제
            CouponDAO.deleteByPolicyIds(ids);
            // 2) 정책 삭제
            CP_policyDAO.deletePolicies(ids);

            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().print("{\"ok\":true}");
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
