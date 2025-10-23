package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.CommDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.util.HashMap;
import java.util.Map;

public class UpdateReviewAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        try{

            //글자 꺠지는거 방지
            request.setCharacterEncoding("UTF-8");
            String raw = request.getParameter("cm_img_url"); // 또는 cm_img_urls
            String rec = (raw == null) ? null : new String(raw.getBytes(java.nio.charset.StandardCharsets.ISO_8859_1), java.nio.charset.StandardCharsets.UTF_8);

            HttpSession session = request.getSession();
            Object mb = session.getAttribute("mb_idx");
            String mbIdx = (mb != null) ? String.valueOf(mb) : null;

            String cmIdx = request.getParameter("cm_idx");
            String star  = request.getParameter("cm_star");

            String contentRaw = request.getParameter("cm_content");
            String contentFixed = fixIfMojibake(contentRaw);

            String visible = request.getParameter("cm_visible"); // 0/1

//          이미지 이름 깨지는거 고치기
            String imgUrlParam = request.getParameter("cm_img_url");
            String imgUrlFixed = fixIfMojibake(imgUrlParam);

            if(mbIdx==null || cmIdx==null || star==null){
                request
                        .setAttribute("msg","필수 값 누락");
                return "/WEB-INF/error.jsp";
            }

            Map<String,Object> p = new HashMap<>();

            p.put("mb_idx", mbIdx);
            p.put("cm_idx", cmIdx);
            p.put("cm_star", Integer.parseInt(star));
            p.put("cm_content", contentFixed);
            p.put("cm_visible", ("0".equals(visible)?0:1));

            p.put("cm_img_url", imgUrlFixed);

            System.out.println("[Edit] param cm_img_url = " + imgUrlParam);

            int up = CommDAO.updateReviewOwn(p);
            if(up>0){
                System.out.println("suvccess");
                return
                    request.getContextPath() + "/Controller?type=MyReview#tab-list";
            }else{
                request.setAttribute("msg","리뷰 수정 실패");
                return "/WEB-INF/error.jsp";
            }
        }catch(Exception e){
            e.printStackTrace();
            request.setAttribute("msg","서버 오류");
            return "/WEB-INF/error.jsp";
        }
    }
    private String fixIfMojibake(String s) {
        if (s == null) return null;
        // 흔한 깨짐 문자 패턴(Ã, � 등)이 있으면 복구 시도
        if (s.indexOf('Ã') >= 0 || s.indexOf('�') >= 0) {
            try {
                String rec = new String(s.getBytes(java.nio.charset.StandardCharsets.ISO_8859_1),
                        java.nio.charset.StandardCharsets.UTF_8);
                // 복구 결과가 더 이상 깨진 흔적이 없으면 그걸 사용
                if (rec.indexOf('Ã') < 0 && rec.indexOf('�') < 0) {
                    return rec;
                }
            } catch (Exception ignore) {}
        }
        return s; // 원래가 정상일 때는 건드리지 않음
    }
}
