package editor.filter;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.net.URLDecoder;
import java.nio.file.*;
import java.text.Normalizer;
public class StaticImageServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String uri = req.getRequestURI();                 // /컨텍스트포함전체경로
        String ctx = req.getContextPath();               // /프로젝트컨텍스트
        String rel = uri.substring(ctx.length());        // /assets/img/%EA%B3%A0...37.jpg or /assets/img/고양이37.jpg

        // 1) URL 디코딩 (UTF-8) + NFC 정규화 (맥/NFD 대비)
        String decoded = URLDecoder.decode(rel, "UTF-8");
        decoded = Normalizer.normalize(decoded, Normalizer.Form.NFC);

        ServletContext app = getServletContext();
        String root = app.getRealPath("/");              // 웹앱 루트 물리 경로
        if (root == null) { resp.sendError(500); return; }

        // 2) 디렉터리 탈출 방지 + 실제 파일 경로 해석
        Path base = Paths.get(root).toAbsolutePath().normalize();
        Path target = base.resolve(decoded.startsWith("/") ? decoded.substring(1) : decoded).normalize();
        if (!target.startsWith(base)) { resp.sendError(403); return; }

        // 3) 파일 존재 확인. 없으면 NFD로도 한 번 더 시도
        if (!Files.exists(target) || Files.isDirectory(target)) {
            Path parent = target.getParent();
            String name = target.getFileName().toString();
            String nfd = Normalizer.normalize(name, Normalizer.Form.NFD);
            if (parent != null) {
                Path alt = parent.resolve(nfd).normalize();
                if (Files.exists(alt) && !Files.isDirectory(alt)) target = alt;
            }
        }
        if (!Files.exists(target) || Files.isDirectory(target)) { resp.sendError(404); return; }

        // 4) MIME + 캐시 헤더 + 스트리밍
        String mime = app.getMimeType(target.getFileName().toString());
        if (mime == null) mime = "application/octet-stream";
        resp.setContentType(mime);
        resp.setHeader("Cache-Control", "public, max-age=31536000, immutable");
        resp.setContentLengthLong(Files.size(target));

        try (InputStream in = Files.newInputStream(target);
             OutputStream out = resp.getOutputStream()) {
            byte[] buf = new byte[8192]; int n;
            while ((n = in.read(buf)) != -1) out.write(buf, 0, n);
        }
    }
}