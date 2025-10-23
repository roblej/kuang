package editor.action.customer.mypage;

import com.oreilly.servlet.MultipartRequest;
import com.oreilly.servlet.multipart.DefaultFileRenamePolicy;
import editor.action.Action;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;

//리뷰 등록 공통 이미지 업로드 핸들러
public class UploadReviewImgAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        ServletContext app = request.getServletContext();
        String saveDir = app.getRealPath("/review_img");

        try {
            // 0) 요청/응답 인코딩을 최상단에서 고정
            request.setCharacterEncoding("UTF-8");
            response.setCharacterEncoding("UTF-8");

            // 1) realPath 보정
            if (saveDir == null) {
                String root = app.getRealPath("/");
                if (root == null) throw new IllegalStateException("realPath is null");
                if (!root.endsWith(File.separator)) root = root + File.separator;
                saveDir = root + "review_img";
            }

            File dir = new File(saveDir);
            if (!dir.exists() && !dir.mkdirs()) {
                throw new IllegalStateException("Cannot create upload directory: " + saveDir);
            }

            // 2) 멀티파트 파싱
            MultipartRequest mr = new MultipartRequest(
                    request, saveDir, 5 * 1024 * 1024, "UTF-8",
                    new DefaultFileRenamePolicy()
            );

            // 3) 필드명 보정
            String field = "upload";
            File f = mr.getFile(field);
            if (f == null) {
                java.util.Enumeration<?> names = mr.getFileNames();
                if (names != null && names.hasMoreElements()) {
                    field = (String) names.nextElement();
                    f = mr.getFile(field);
                }
            }

            // 4) 저장된 파일명 (디스크상의 실제 이름)
            String savedName = (f != null) ? mr.getFilesystemName(field) : null;

            // 5) 파일명이 모지바케(ë…류)로 보이면, 즉시 UTF-8로 재해석해서 rename
            if (savedName != null && looksLikeMojibake(savedName)) {
                String fixed = new String(savedName.getBytes("ISO-8859-1"), "UTF-8");
                // 혹시 동일 이름이 있으면 RenamePolicy처럼 (1) (2) 붙이기
                File fixedFile = uniqueFile(dir, fixed);
                boolean renamed = f.renameTo(fixedFile);
                if (renamed) {
                    f = fixedFile;
                    savedName = fixedFile.getName();
                }
            }

            System.out.println("[UploadReviewImg] saveDir=" + saveDir
                    + ", field=" + field + ", fname=" + savedName);

            // 6) JSON 응답 (항상 UTF-8로)
            response.setContentType("application/json; charset=UTF-8");

            if (savedName != null) {
                String url = request.getContextPath() + "/review_img/" + savedName;

                // JSON 안전하게: 쌍따옴표/역슬래시 이스케이프
                String safeUrl = url.replace("\\", "\\\\").replace("\"", "\\\"");
                response.getWriter().write("{\"img_url\":\"" + safeUrl + "\"}");
            } else {
                response.getWriter().write("{\"error\":\"no_file\"}");
            }
            response.getWriter().flush();

        } catch (Exception e) {
            e.printStackTrace();
            try {
                response.setContentType("application/json; charset=UTF-8");
                response.getWriter().write("{\"error\":\"exception\"}");
                response.getWriter().flush();
            } catch (Exception ignore) {}
        }
        return "";
    }

    // ───────────────── helpers ─────────────────

    // 간이 휴리스틱: ISO-8859-1로 보이는 바이트 패턴(ë, ì, �� 등)이 섞였는지 검사
    private boolean looksLikeMojibake(String name) {
        // 흔히 보이는 패턴 몇 개로 가볍게 판단
        return name.contains("ë") || name.contains("ì") || name.contains("") || name.contains("");
    }

    // 같은 이름이 있으면 (1), (2) 붙여 충돌 회피
    private File uniqueFile(File dir, String baseName) {
        File candidate = new File(dir, baseName);
        if (!candidate.exists()) return candidate;

        String fn = baseName;
        String ext = "";
        int dot = baseName.lastIndexOf('.');
        if (dot > 0) {
            fn = baseName.substring(0, dot);
            ext = baseName.substring(dot); // includes '.'
        }

        int i = 1;
        while (true) {
            File f = new File(dir, fn + "(" + i + ")" + ext);
            if (!f.exists()) return f;
            i++;
        }
    }
}