package editor.action.admin;

import editor.action.Action;
import editor.dao.CP_policyDAO;
import mybatis.vo.CP_policyVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Admin_coupon_policySearchAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        // 인코딩
        response.setContentType("text/html;charset=UTF-8");

        // 검색 조건 및 페이징 처리
        String searchType = request.getParameter("searchType");
        String searchKeyword = request.getParameter("searchKeyword");

        int page = 1;
        try {
            page = Integer.parseInt(request.getParameter("page"));
        } catch (Exception e) {
            // 기본값 유지
        }

//       발급조건 검색 한글로도 검색 가능하게 매핑
        String autoCondCode = null;
        if ("p_auto_condition".equals(searchType) && searchKeyword != null) {
            String kw = searchKeyword.trim();
            if (kw.contains("회원")){
                autoCondCode = "signup";
            }
            else if (kw.contains("생일")){
                autoCondCode = "birthday";
            }
            else if (kw.contains("브론즈")){
                autoCondCode = "rank_0";
            }
            else if (kw.contains("실버")){
                autoCondCode = "rank_1";
            }
            else if (kw.contains("골드")){
                autoCondCode = "rank_2";
            }
            else if (kw.contains("전체")){
                autoCondCode = "all";
            }
            // 사용자가 이미 코드로 넣은 경우도 허용
            else if (kw.matches("signup|birthday|rank_0|rank_1|rank_2|all")) {
                autoCondCode = kw;
            }
        }

        int pageSize = 10;
        int startRow = (page - 1) * pageSize;

        Map<String, Object> map = new HashMap<>();
        map.put("searchType", searchType);
        map.put("searchKeyword", searchKeyword);
        map.put("autoCondCode", autoCondCode);
        map.put("startRow", startRow);
        map.put("pageSize", pageSize);

        // DAO 처리
        List<CP_policyVO> list = CP_policyDAO.selectBySearch(map);
        int totalCount = CP_policyDAO.countBySearch(map);

        // 검색 결과 JSP에 전달
        request.setAttribute("couponlist", list);
        request.setAttribute("page", page);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("totalCount", totalCount);

        // 검색 조건도 다시 내려줘야 페이징에서 유지 가능
        request.setAttribute("searchType", searchType);
        request.setAttribute("searchKeyword", searchKeyword);

        // Ajax 응답용 JSP만 반환
        return "/admin/Admin_coupon_search_result.jsp";
    }
}
