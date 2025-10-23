package editor.action.customer.onetoone;

import com.oreilly.servlet.MultipartRequest;
import com.oreilly.servlet.multipart.DefaultFileRenamePolicy;
import editor.action.Action;
import editor.dao.CommDAO;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.util.Enumeration;
import java.util.ArrayList;
import java.util.List;

public class addonetoAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String viewPath = null;
        MultipartRequest mr = null;

        try {
            HttpSession session = request.getSession();
            String mb_idx = (String) session.getAttribute("mb_idx");

            if (mb_idx == null) {
                return "redirect:Controller?type=login";
            }

            ServletContext application = request.getServletContext();
            // 업로드 실제 경로: 기존과 동일 (원래 product_img 사용 중)
            String realPath = application.getRealPath("/product_img");

            // MultipartRequest 생성 (파일 업로드 처리)
            mr = new MultipartRequest(
                    request,
                    realPath,
                    1024 * 1024 * 20,  // 총 20MB 정도로 여유(필요시 조정)
                    "utf-8",
                    new DefaultFileRenamePolicy()
            );

            String cm_products_idx = mr.getParameter("cm_products_idx");
            String cm_content      = mr.getParameter("cm_content");
            String cm_oi_idx       = mr.getParameter("cm_oi_idx");
            String cm_category     = mr.getParameter("cm_category");

            // === 여러 파일 수집 → URL 리스트 만들기 ===
            List<String> urlList = new ArrayList<>();

            // COS는 같은 필드명으로 multiple을 쓰면 마지막만 오는 경우가 있음.
            // 그래서 JSP에서 file0, file1, ... 처럼 서로 다른 name으로 만들어 보냈음.
            // 여기서는 getFileNames()로 모두 순회한다.
            Enumeration<?> fileNames = mr.getFileNames();
            while (fileNames.hasMoreElements()) {
                String inputName = (String) fileNames.nextElement(); // 예: "file0", "file1", ...
                File f = mr.getFile(inputName);
                if (f != null && f.length() > 0) {
                    // 저장된 파일명(리네임 반영)
                    String saved = mr.getFilesystemName(inputName);
                    // URL 경로로 변환하여 리스트에 추가
                    urlList.add("/product_img/" + saved);
                }
            }

            // URL JSON 문자열 만들기 (의존 없이 수동 조립)
            String cm_img_url_json = null;
            if (!urlList.isEmpty()) {
                StringBuilder sb = new StringBuilder();
                sb.append("[");
                for (int i = 0; i < urlList.size(); i++) {
                    if (i > 0) sb.append(",");
                    sb.append("\"").append(escapeJson(urlList.get(i))).append("\"");
                }
                sb.append("]");
                cm_img_url_json = sb.toString();
            } else {
                // 첨부가 전혀 없으면 null 혹은 빈 문자열 중 하나 선택
                cm_img_url_json = null; // DB 컬럼이 NULL 허용이면 이게 깔끔
            }

            // DAO 호출: 단일 URL이 아니라 JSON 문자열을 보낸다.
            // CommDAO.oneadd의 시그니처가 단일 URL을 가정했다면, 해당 파라미터를 cm_img_url_json으로 그대로 넘기면 됨.
            int result = CommDAO.oneadd(mb_idx, cm_products_idx, cm_img_url_json, cm_content, cm_oi_idx, cm_category);

            if (result > 0) {
                System.out.println("1:1 문의 저장 성공");
                viewPath = "/Controller?type=MyQnA";
            } else {
                System.out.println("1:1 문의 저장 실패");
                request.setAttribute("errorMessage", "문의 접수에 실패했습니다.");
                viewPath = "/Controller?type=goOneToOne";
            }

        } catch (IOException e) {
            e.printStackTrace();
            System.out.println("파일 업로드 중 오류가 발생했습니다.");
            request.setAttribute("errorMessage", "파일 업로드 중 오류가 발생했습니다.");
            viewPath = "/Controller?type=goOneToOne";
        } catch (Exception e) {
            e.printStackTrace();
            System.out.println("문의 접수 중 예외가 발생했습니다.");
            request.setAttribute("errorMessage", "문의 접수 중 오류가 발생했습니다.");
            viewPath = "/Controller?type=goOneToOne";
        }

        return viewPath;
    }

    // 간단한 JSON 이스케이프 (큰따옴표와 역슬래시만 처리)
    private static String escapeJson(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder(s.length() + 16);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c == '\"' || c == '\\') {
                sb.append('\\').append(c);
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }
}
