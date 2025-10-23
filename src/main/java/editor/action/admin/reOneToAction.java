package editor.action.admin;

import editor.action.Action;
import editor.dao.RecommDAO;
import mybatis.vo.AdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

public class reOneToAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String parentCommIdx = request.getParameter("cm_idx");
        String content = request.getParameter("oneto_content");
        String searchType = request.getParameter("searchType");
        String page = request.getParameter("page"); // page 파라미터 추가

        // 2. 세션에서 관리자(작성자) 정보 가져오기
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");

        if (admin == null) {
            return "/admin/Admin_Login.jsp";
        }
        String adminIdx = admin.getAd_idx(); // 관리자 테이블의 PK

        // 3. DB에 저장할 데이터 Map으로 만들기
        Map<String, Object> map = new HashMap<>();
        map.put("rc_cm_idx", parentCommIdx);
        map.put("rc_ad_idx", adminIdx);
        map.put("rc_comment", content);

        // 4. DAO를 통해 DB에 저장
        int result = RecommDAO.addRecomm(map);

        String finalSearchType = "20";
        if ("30".equals(searchType)) {
            finalSearchType = "30";
        }

        // 5. 결과에 따라 페이지 이동 (PRG 패턴)
        // 답변 등록 후, 원래 보던 페이지와 검색 타입으로 리다이렉트
        String redirectUrl = "/Controller?type=onetomanage&searchType=" + searchType;
        if (page != null && !page.isEmpty()) {
            redirectUrl += "&page=" + page;
        }
        System.out.println("AddReplyAction redirecting to: " + redirectUrl);
        return redirectUrl;
    }
}
