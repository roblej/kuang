package editor.action.customer.mypage;

import com.oreilly.servlet.MultipartRequest;
import com.oreilly.servlet.multipart.DefaultFileRenamePolicy;
import editor.action.Action;
import editor.dao.MyPageDAO;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.IOException;
import java.util.Enumeration;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class EditQnAAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String viewPath = null;
        MultipartRequest mr = null;

        try {
            // 1. MultipartRequest를 사용하여 요청을 처리합니다.
            ServletContext application = request.getServletContext();
            String realPath = application.getRealPath("/product_img");

            mr = new MultipartRequest(
                    request,
                    realPath,
                    1024 * 1024 * 20, // 최대 20MB
                    "utf-8",
                    new DefaultFileRenamePolicy()
            );

            // 2. 파라미터와 기존 이미지 URL을 가져옵니다.
            String cm_idx = nvl(mr.getParameter("cm_idx"));
            String cm_content = nvl(mr.getParameter("cm_content"));
            String final_old_cm_img_url = nvl(mr.getParameter("cm_img_url")); // ★ JSP에서 업데이트된 최종 기존 이미지 JSON 문자열
            String cm_date = nvl(mr.getParameter("cm_date"));

            // 3. 기존 이미지 URL 리스트와 새로 업로드된 URL 리스트를 병합
            List<String> combinedUrls = new ArrayList<>();

            // 3-1. 기존 이미지 URL 추가 (JSON 배열 파싱)
            List<String> oldUrls = parseImgJson(final_old_cm_img_url);
            combinedUrls.addAll(oldUrls);

            // 3-2. 새로 업로드된 파일의 URL 추가
            Enumeration<?> fileNames = mr.getFileNames();
            while (fileNames.hasMoreElements()) {
                String inputName = (String) fileNames.nextElement();
                File f = mr.getFile(inputName);
                if (f != null && f.length() > 0) {
                    String saved = mr.getFilesystemName(inputName);
                    combinedUrls.add("/product_img/" + saved);
                }
            }

            // 4. 최종 URL 리스트를 JSON 문자열로 변환
            String cm_img_url_json = createJsonFromList(combinedUrls);

            // 5. DAO 함수에 전달할 Map 객체를 생성하고 put
            Map<String, Object> map = new HashMap<>();
            map.put("cm_idx", cm_idx);
            map.put("cm_content", cm_content);
            map.put("cm_img_url", cm_img_url_json);
            map.put("cm_date", cm_date);

            // 6. DAO를 호출하여 데이터베이스를 업데이트합니다.
            int result = MyPageDAO.edit_QnA(map);

            if (result > 0) {
                //문의 수정 성공
                viewPath = "/Controller?type=MyQnA";
            } else {
                //문의 수정 실패
                request.setAttribute("errorMessage", "문의 수정에 실패했습니다.");
                viewPath = "/Controller?type=MyQnA";
            }

        } catch (IOException e) {
            e.printStackTrace();
            System.out.println("파일 업로드 중 오류가 발생했습니다.");
            request.setAttribute("errorMessage", "파일 업로드 중 오류가 발생했습니다.");
            viewPath = "/Controller?type=MyQnA";
        } catch (Exception e) {
            e.printStackTrace();
            System.out.println("문의 수정 중 예외가 발생했습니다.");
            request.setAttribute("errorMessage", "문의 수정 중 오류가 발생했습니다.");
            viewPath = "/Controller?type=MyQnA";
        }

        return viewPath;
    }

    private String nvl(String s) {
        return (s == null) ? "" : s;
    }

    // JSON 문자열을 List<String>으로 파싱하는 헬퍼 메서드
    private List<String> parseImgJson(String raw) {
        List<String> urls = new ArrayList<>();
        if (raw == null || raw.trim().isEmpty() || !raw.trim().startsWith("[")) {
            return urls;
        }
        try {
            // JSTL c:out의 &quot;를 "로 복원
            String jsonStr = raw.trim().replace("&quot;", "\"");
            // JSON 배열을 파싱하여 URL 목록을 추출
            com.google.gson.JsonParser parser = new com.google.gson.JsonParser();
            com.google.gson.JsonArray jsonArray = parser.parse(jsonStr).getAsJsonArray();
            for (com.google.gson.JsonElement element : jsonArray) {
                urls.add(element.getAsString());
            }
        } catch (Exception e) {
            System.err.println("기존 이미지 URL 파싱 오류: " + e.getMessage());
        }
        return urls;
    }

    // URL 리스트를 JSON 문자열로 만드는 헬퍼 메서드
    private String createJsonFromList(List<String> urls) {
        if (urls == null || urls.isEmpty()) {
            return null;
        }
        StringBuilder sb = new StringBuilder();
        sb.append("[");
        for (int i = 0; i < urls.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append("\"").append(escapeJson(urls.get(i))).append("\"");
        }
        sb.append("]");
        return sb.toString();
    }

    // 간단한 JSON 이스케이프
    private String escapeJson(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder();
        for (char c : s.toCharArray()) {
            if (c == '"' || c == '\\') {
                sb.append('\\').append(c);
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }
}