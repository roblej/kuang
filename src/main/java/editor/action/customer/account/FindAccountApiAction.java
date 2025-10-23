package editor.action.customer.account;

import com.google.gson.Gson;
import editor.action.Action;
import editor.dao.MembersDAO;
import editor.dao.PasswordResetDAO;
import editor.util.Mailer;
import editor.util.TokenUtil;
import mybatis.vo.MembersVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.net.URLEncoder;
import java.sql.Timestamp;
import java.util.*;

public class FindAccountApiAction implements Action {
    // JSON 변환기임.
    private final Gson gson = new Gson();

    @Override
    public String execute(HttpServletRequest req, HttpServletResponse res) {
        // 응답을 JSON 타입으로 보낼 거임. UTF-8로 설정함.
        res.setCharacterEncoding("UTF-8");
        res.setContentType("application/json; charset=UTF-8");

        // 요청 받은 op(작업)이 뭔지 체크함.
        String op = req.getParameter("op");   // findId | requestPwReset | requestPwResetConfirm
        // 결과를 담을 Map을 미리 만들어 둠.
        Map<String, Object> out = new HashMap<>();
        try {
            // op 값이 뭔지에 따라 분기 처리함.
            if ("findId".equals(op)) {
                // 이름이랑 이메일 값 받아옴.
                String name = req.getParameter("mb_name");
                String email = req.getParameter("mb_email");

                // 이름이랑 이메일로 DB에서 회원 정보 찾아옴.
                List<MembersVO> list = MembersDAO.findByNameAndEmail(name, email);
                List<String> ids = new ArrayList<>();
                // DB에서 찾은 결과가 있으면 ID만 따로 리스트에 담음.
                if (list != null) {
                    for (MembersVO m : list) {
                        if (m.getMb_id() != null) ids.add(m.getMb_id());
                    }
                }
                // 성공 여부랑 찾은 ID 목록을 결과에 담음.
                out.put("success", true);
                out.put("ids", ids);

            } else if ("requestPwReset".equals(op)) {
                // 이름이랑 이메일 값 받아옴.
                String name  = req.getParameter("mb_name");
                String email = req.getParameter("mb_email");
                // 이름이랑 이메일로 DB에서 회원 정보 찾아옴.
                List<MembersVO> accounts = MembersDAO.findByNameAndEmail(name, email);

                // 검색 결과가 없으면 실패 메시지 담음.
                if (accounts == null || accounts.isEmpty()) {
                    out.put("success", false);
                    out.put("message", "해당 이메일의 회원을 찾을 수 없음.");
                    // 딱 하나만 찾았으면 바로 비밀번호 재설정 링크 발송함.
                } else if (accounts.size() == 1) {
                    // 바로 발급/발송
                    MembersVO m = accounts.get(0);
                    // 혹시 전에 발급된 토큰이 있으면 무효화 처리함.
                    PasswordResetDAO.invalidateOld(m.getMb_idx());
                    // 랜덤 토큰 하나 만들고,
                    String raw  = TokenUtil.generateRawToken();
                    // 토큰을 해시화해서 보안 강화함.
                    String hash = TokenUtil.sha256(raw);
                    // 만료 시간을 30분 뒤로 설정함.
                    Timestamp exp = new Timestamp(System.currentTimeMillis() + 30*60*1000L);
                    // 토큰 정보를 DB에 저장함.
                    PasswordResetDAO.insertToken(m.getMb_idx(), hash, exp);

                    // 비밀번호 재설정 링크 만듬.
                    String link = buildResetLink(req, raw);
                    // 이메일 보내는 함수 호출해서 링크 발송함.
                    Mailer.send(email, "[크앙] 비밀번호 재설정",
                            "아래 링크에서 새 비밀번호를 설정하세요 (30분 유효)<br><a href=\"" + link + "\">비밀번호 재설정</a>");
                    System.out.println("[issue] raw=" + raw);
                    System.out.println("[issue] hash=" + hash);
                    // 성공 여부랑 발송 여부 담음.
                    out.put("success", true);
                    out.put("sent", true);
                    // 여러 개 찾았으면 후보 목록을 보냄.
                } else {
                    // 후보 목록 반환
                    out.put("success", true);
                    out.put("sent", false);
                    List<Map<String, Object>> cands = new ArrayList<>();
                    // 찾은 회원들 정보를 후보 리스트에 넣음.
                    for (MembersVO m : accounts) {
                        Map<String, Object> c = new HashMap<>();
                        c.put("mb_idx", m.getMb_idx());
                        c.put("mb_id",  m.getMb_id());
                        c.put("mb_name", m.getMb_name());
                        cands.add(c);
                    }
                    // 후보 목록을 결과에 담음.
                    out.put("candidates", cands);
                }

            } else if ("requestPwResetConfirm".equals(op)) {
                // 이메일이랑 선택한 계정 인덱스(mbIdx) 받아옴.
                String email = req.getParameter("mb_email");
                String mbIdx = req.getParameter("mb_idx");

                // 계정 선택 안했으면 실패 메시지 담음.
                if (mbIdx == null || mbIdx.isEmpty()) {
                    out.put("success", false);
                    out.put("message", "계정을 선택해야 함.");
                } else {
                    // 이전 토큰들 무효화함.
                    PasswordResetDAO.invalidateOld(mbIdx);
                    // 새 토큰 만들고 해시화함.
                    String raw  = TokenUtil.generateRawToken();
                    String hash = TokenUtil.sha256(raw);
                    // 만료 시간 30분으로 설정함.
                    Timestamp exp = new Timestamp(System.currentTimeMillis() + 30*60*1000L);
                    // 새 토큰 DB에 저장함.
                    PasswordResetDAO.insertToken(mbIdx, hash, exp);
                    System.out.println("[issue] raw=" + raw);
                    System.out.println("[issue] hash=" + hash);

                    // 비밀번호 재설정 링크 만들고,
                    String link = buildResetLink(req, raw);
                    // 이메일 보냄.
                    Mailer.send(email, "[크앙] 비밀번호 재설정",
                            "아래 링크에서 새 비밀번호를 설정하세요 (30분 유효)<br><a href=\"" + link + "\">비밀번호 재설정</a>");
                    // 성공 여부랑 발송 여부 담음.
                    out.put("success", true);
                    out.put("sent", true);
                }
            } else {
                // op가 이상하면 실패 메시지 담음.
                out.put("success", false);
                out.put("message", "지원하지 않는 op임.");
            }
        } catch (Exception e) {
            // 뭔가 터지면 서버 오류 메시지 담음.
            out.put("success", false);
            out.put("message", "서버 오류: " + e.getMessage());
        }

        try {
            // 결과 Map을 JSON으로 변환해서 응답으로 보냄.
            res.getWriter().write(gson.toJson(out));
        } catch (Exception ignore) {}

        // 컨트롤러에서 포워드 안 하게 빈 문자열 반환함.
        return "";
    }

    // 비밀번호 재설정 링크 만드는 헬퍼 함수임.
    private String buildResetLink(HttpServletRequest req, String raw) {
        String tokenParam;
        try { // 토큰을 URL에 맞게 인코딩함.
            tokenParam = URLEncoder.encode(raw, "UTF-8");
        }
        catch (Exception e) { // 실패하면 그냥 씀.
            tokenParam = raw;
        }

        // 포트 번호 빼고 깔끔하게 URL 만드려고 포트번호 필요한지 체크함.
        int port = req.getServerPort();
        boolean skipPort = ("http".equalsIgnoreCase(req.getScheme()) && port == 80)
                || ("https".equalsIgnoreCase(req.getScheme()) && port == 443);
        // 프로토콜, 서버 이름, 포트, 컨텍스트 경로 합쳐서 링크 원본 만듬.
        String origin = req.getScheme() + "://" + req.getServerName() + (skipPort ? "" : (":" + port)) + req.getContextPath();
        // 최종적으로 완전한 비밀번호 재설정 링크를 반환함.
        return origin + "/Controller?type=resetPwForm&token=" + tokenParam;
    }
}
