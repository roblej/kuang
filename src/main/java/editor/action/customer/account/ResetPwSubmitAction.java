package editor.action.customer.account;

import editor.action.Action;
import editor.dao.MembersDAO;
import editor.dao.PasswordResetDAO;
import editor.util.TokenUtil;
import mybatis.vo.PasswordResetTokenVO;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class ResetPwSubmitAction implements Action {
    @Override
    public String execute(HttpServletRequest req, HttpServletResponse res) {
        final long tsEnter = System.currentTimeMillis();
        System.out.println("=== [ResetPwSubmit] ENTER ts=" + tsEnter + " ===");

        try {
            // 1) 파라미터
            final String rawToken = req.getParameter("token"); // 이메일 링크로부터 전달된 RAW 토큰
            final String pw1 = req.getParameter("pw1");
            final String pw2 = req.getParameter("pw2");

            System.out.println("[ResetPwSubmit] rawToken=" + rawToken);

            // 2) 기본 검증
            if (rawToken == null || rawToken.trim().isEmpty()) {
                req.setAttribute("msg", "토큰이 없습니다.");
                return "/Login/reset_pw_invalid.jsp";
            }
            if (pw1 == null || pw2 == null || !pw1.equals(pw2)) {
                req.setAttribute("msg", "비밀번호가 서로 일치하지 않습니다.");
                req.setAttribute("token", rawToken); // 폼 복귀 시 토큰 유지
                return "/Login/reset_pw_form.jsp";
            }
            if (pw1.length() < 8) {
                req.setAttribute("msg", "비밀번호는 8자 이상이어야 합니다.");
                req.setAttribute("token", rawToken);
                return "/Login/reset_pw_form.jsp";
            }

            // 3) 토큰 해시화 후 DB에서 유효성/만료 확인
            final String hash = TokenUtil.sha256(rawToken);
            final PasswordResetTokenVO prt = PasswordResetDAO.findValidToken(hash);

            System.out.println("[ResetPwSubmit] hash=" + hash);
            System.out.println("[ResetPwSubmit] prt=" + (prt == null ? "null"
                    : ("id=" + prt.getPrt_id() + ", mb_idx=" + prt.getMb_idx())));

            if (prt == null) {
                req.setAttribute("msg", "유효하지 않거나 만료된 토큰입니다.");
                return "/Login/reset_pw_invalid.jsp";
            }

            // 4) 서버에서 mb_idx 획득 (클라이언트에서 안 받음 = 더 안전)
            final String mbIdx = String.valueOf(prt.getMb_idx());

            // 5) 비밀번호 해시 후 업데이트
            final String bcrypt = BCrypt.hashpw(pw1, BCrypt.gensalt(12));
            if (bcrypt == null || bcrypt.isEmpty()) {
                req.setAttribute("msg", "비밀번호 처리 중 오류가 발생했습니다.");
                req.setAttribute("token", rawToken);
                return "/Login/reset_pw_form.jsp";
            }

            System.out.println("[ResetPwSubmit] bcrypt(sample)=" + bcrypt.substring(0, 10) + "...");

            final int updated = MembersDAO.updatePasswordHash(mbIdx, bcrypt);
            System.out.println("[ResetPwSubmit] updated rows=" + updated);

            if (updated <= 0) {
                req.setAttribute("msg", "비밀번호 변경에 실패했습니다.");
                req.setAttribute("token", rawToken);
                return "/Login/reset_pw_form.jsp";
            }

            // 6) 토큰 사용 처리 + 같은 회원의 다른 토큰 무효화(선택)
            PasswordResetDAO.markUsed(prt.getPrt_id());
            PasswordResetDAO.invalidateOld(mbIdx);

            System.out.println("=== [ResetPwSubmit] DONE ts=" + System.currentTimeMillis() + " ===");
            return "/Login/reset_pw_done.jsp";

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("msg", "처리 중 오류가 발생했습니다.");
            return "/Login/reset_pw_invalid.jsp";
        }
    }
}