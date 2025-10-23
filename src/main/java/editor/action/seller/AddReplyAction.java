package editor.action.seller;

import editor.action.Action;
import editor.dao.RecommDAO; // RecommDAO import
import mybatis.vo.AdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

public class AddReplyAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // 1. 파라미터 받기
        String parentCommIdx = request.getParameter("cm_idx"); // 코멘트 인덱스
        String content = request.getParameter("reply_content"); // 답변내용
        String searchType = request.getParameter("searchType"); // 되돌아갈때 사용할 코멘트의 카테고리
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

        // 5. 결과에 따라 페이지 이동 (PRG 패턴)
        String finalSearchType = "0";
        if ("1".equals(searchType)) {
            finalSearchType = "1";
        }else if ("10".equals(searchType)) {
            finalSearchType = "10";
        }

        // page 파라미터를 리다이렉트 URL에 포함
        String redirectUrl = "/Controller?type=orderComment&searchType=" + finalSearchType;
        if (page != null && !page.isEmpty()) {
            redirectUrl += "&page=" + page;
        }
        System.out.println("AddReplyAction redirecting to: " + redirectUrl);
        return redirectUrl;
    }
}
