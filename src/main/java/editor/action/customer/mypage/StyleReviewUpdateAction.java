package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.CommDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

public class StyleReviewUpdateAction implements Action {
    //스타일 리뷰에서 등록 눌렀을떄
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        try {
            //글자 꺠지는거 방지용
            request.setCharacterEncoding("UTF-8");
            response.setCharacterEncoding("UTF-8");
            response.setContentType("application/json; charset=UTF-8");

            HttpSession session = request.getSession();
            Object mb = session.getAttribute("mb_idx");
            String mbIdx = (mb != null) ? String.valueOf(mb) : null;

            String cmIdx    = request.getParameter("cm_idx");
            String content  = request.getParameter("cm_content");
            String imgUrl   = request.getParameter("cm_img_url");

            if (mbIdx == null || cmIdx == null) {
                request.setAttribute("msg", "필수 값 누락");
                return "/WEB-INF/error.jsp";
            }
            // 스타일 리뷰: 최소 1장 이미지 유지
            if (imgUrl == null || imgUrl.trim().isEmpty()) {
                request.setAttribute("msg", "이미지 1장 이상이 필요합니다.");
                return "/WEB-INF/error.jsp";
            }

            Map<String, Object> p = new HashMap<>();
            p.put("mb_idx", mbIdx);
            p.put("cm_idx", cmIdx);
            p.put("cm_content", content);
            p.put("cm_img_url", imgUrl);
            p.put("cm_visible", 1);   // 공개 고정
            p.put("cm_category", 5);  // 스타일 고정
            // 별점 없음

            int up = CommDAO.updateStyleOwn(p);
            if (up > 0) {
                return request.getContextPath() + "/Controller?type=MyReview#tab-list";
            } else {
                request.setAttribute("msg", "리뷰 수정 실패");
                return "/WEB-INF/error.jsp";
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("msg", "서버 오류");
            return "/WEB-INF/error.jsp";
        }
    }
}
