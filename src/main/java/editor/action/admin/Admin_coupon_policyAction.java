package editor.action.admin;

import editor.action.Action;
import editor.dao.CP_policyDAO;
import mybatis.vo.CP_policyVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Admin_coupon_policyAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String searchType = request.getParameter("searchType");
        String searchKeyword = request.getParameter("searchKeyword");

        int page = 1;
        int pageSize = 10;
        if (request.getParameter("page") != null) {
            page = Integer.parseInt(request.getParameter("page"));
        }
        int startRow = (page - 1) * pageSize;

        List<CP_policyVO> list;
        int totalCount;

        if (searchType != null && searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            // 검색 조건이 있는 경우
            Map<String, Object> map = new HashMap<>();
            map.put("searchType", searchType);
            map.put("searchKeyword", searchKeyword);
            map.put("startRow", startRow);
            map.put("pageSize", pageSize);

            list = CP_policyDAO.selectBySearch(map);
            totalCount = CP_policyDAO.countBySearch(map);
        } else {
            // 검색 조건이 없는 경우
            list = CP_policyDAO.selectAll(startRow, pageSize);
            totalCount = CP_policyDAO.countAll();
        }

        request.setAttribute("couponlist", list);
        request.setAttribute("page", page);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("totalCount", totalCount);

        request.setAttribute("contentPage", "/admin/Admin_coupon_policy.jsp");
        return "/template/Admin_template.jsp";
    }
}
