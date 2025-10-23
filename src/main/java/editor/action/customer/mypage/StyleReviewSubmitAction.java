package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.CommDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

public class StyleReviewSubmitAction implements Action {


    //스타일리뷰쓰기 등록 눌렀을때
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        try {

            //글자 깨지는거 방지용
            request.setCharacterEncoding("UTF-8");
            response.setCharacterEncoding("UTF-8");
            response.setContentType("application/json; charset=UTF-8");

            String raw = request.getParameter("cm_img_url"); // 또는 cm_img_urls
            String rec = (raw == null) ? null : new String(raw.getBytes(java.nio.charset.StandardCharsets.ISO_8859_1), java.nio.charset.StandardCharsets.UTF_8);
            System.out.println("[DEBUG] cm_img_url raw=" + raw);
            System.out.println("[DEBUG] cm_img_url rec=" + rec);

            //session받기
            HttpSession session = request.getSession();
            Object mb = session.getAttribute("mb_idx");
            String mbIdx = (mb != null) ? String.valueOf(mb) : null;

            String oiIdx   = request.getParameter("oi_idx");
            String pdIdx   = request.getParameter("pd_idx");
            String content = request.getParameter("cm_content");
            String imgUrl  = request.getParameter("cm_img_url"); // JSON or 단일 문자열

            //별점 이거 없어도 아래에서 처리해줄거긴함
            String star = request.getParameter("cm_star");

            // 스타일 리뷰: 사진 필수
            boolean hasImage = (imgUrl != null && !imgUrl.trim().isEmpty());

            // 유효성
            if (mbIdx == null || oiIdx == null || pdIdx == null || !hasImage) {
                request.setAttribute("msg", "필수 값 누락(사진 포함)");
                return "/WEB-INF/error.jsp";
            }

            Map<String, Object> map = new HashMap<>();
            map.put("cm_member_idx", mbIdx);
            map.put("cm_products_idx", pdIdx);
            map.put("cm_oi_idx", oiIdx);
            map.put("cm_img_url", imgUrl);
            map.put("cm_content", content);
            map.put("cm_visible", 1);     // 공개 고정
            map.put("cm_category", 5);    // 스타일 리뷰 고정
            map.put("cm_star", null);     // 스타일리뷰니 별점 없음

            // 스타일 리뷰: 무조건 1000 포인트. 사진 필수
            int ok = CommDAO.writeStyleWithPoint(map);

            if (ok > 0) {
                return request.getContextPath() + "/Controller?type=MyReview#tab-list";
            } else {
                request.setAttribute("msg", "리뷰 저장 실패(중복 or DB 오류)");
                return "/WEB-INF/error.jsp";
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("msg", "서버 오류");
            return "/WEB-INF/error.jsp";
        }
    }
}
