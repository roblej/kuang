package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.CommDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.HashMap;
import java.util.Map;


public class SubmitReviewAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        try {

            //디버깅용 sout
            request.setCharacterEncoding("UTF-8"); // POST일 때만 영향, 넣어도 무해
            String raw = request.getParameter("cm_img_url"); // 또는 cm_img_urls
            String rec = (raw == null) ? null : new String(raw.getBytes(java.nio.charset.StandardCharsets.ISO_8859_1), java.nio.charset.StandardCharsets.UTF_8);

            //세션 저장
            HttpSession session = request.getSession();
            Object mb = session.getAttribute("mb_idx");
            String mbIdx = (mb != null) ? String.valueOf(mb) : null;

            String oiIdx = request.getParameter("oi_idx");
            String pdIdx = request.getParameter("pd_idx");
            //평점 받기 위해
            String star = request.getParameter("cm_star"); //별점
            String content  = request.getParameter("cm_content");//내용

            //작성일때 공개 비공개 안되는이유 여깄었음
            //cm_visible값이 있는지 없는지만 확인해서 있으면 1로 박아버려서
            // 공개를 체크하든 비체크하든 0,1이 넘어가서 값이 있으니 1로 처리하고있었음
            String visParam = request.getParameter("cm_visible");
            int visible = "0".equals(visParam) ? 0 : 1;

            // ajax로 선업로드된 이미지 URL만 받음
            String imgUrl = request.getParameter("cm_img_url");
            System.out.println("[ReviewSave] cm_img_url param = " + imgUrl);
            boolean hasImage = (imgUrl != null && !imgUrl.trim().isEmpty());

            //유효성 검사
            if (mbIdx == null || oiIdx == null || pdIdx == null || star == null) {
                request.setAttribute("msg", "필수 값 누락");
                return "/WEB-INF/error.jsp";
            }

            Map<String, Object> map = new HashMap<>();
            map.put("cm_member_idx", mbIdx);
            map.put("cm_products_idx", pdIdx);
            map.put("cm_oi_idx", oiIdx);
            map.put("cm_star", Integer.parseInt(star));
            map.put("cm_img_url", imgUrl); //url만 저장
            map.put("cm_content", content);
            map.put("cm_visible", visible);

            // 사진이면 1000, 아니면 500포인트
            int ok = CommDAO.writeWithPoint(map, hasImage);

            if (ok > 0) {
                // 저장 후: MyReview로 이동 + #tab-list 로 탭 전환
                return
                    request.getContextPath() + "/Controller?type=MyReview#tab-list";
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
