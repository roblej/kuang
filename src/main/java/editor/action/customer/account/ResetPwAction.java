package editor.action.customer.account;

import editor.action.Action;
import editor.dao.MembersDAO;
import editor.dao.PasswordResetDAO;
import editor.util.TokenUtil;
import mybatis.vo.PasswordResetTokenVO;
import org.mindrot.jbcrypt.BCrypt; // jBCrypt 의존성 필요

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class ResetPwAction implements Action {
    @Override
    public String execute(HttpServletRequest req, HttpServletResponse res) {

        try {
            String rawToken = req.getParameter("token"); // 메일에서 들어온 사용자의 토큰
            String mbIdx    = req.getParameter("mb_idx");
            String newPw    = req.getParameter("newPw");
            String newPw2   = req.getParameter("newPw2");

            if (rawToken == null || mbIdx == null) {
                req.setAttribute("msg", "잘못된 요청입니다.");
                return "/Login/reset_pw_invalid.jsp";
            }
            if (newPw == null || !newPw.equals(newPw2)) {
                req.setAttribute("msg", "비밀번호가 일치하지 않습니다.");
                // 다시 폼으로
                req.setAttribute("token", rawToken);
                req.setAttribute("mb_idx", mbIdx);
                return "/Login/reset_pw_form.jsp";
            }
            // 간단한 정책 예: 8자 이상
            if (newPw.length() < 8) {
                req.setAttribute("msg", "비밀번호는 8자 이상이어야 합니다.");
                req.setAttribute("token", rawToken);
                req.setAttribute("mb_idx", mbIdx);
                return "/Login/reset_pw_form.jsp";
            }

            // 토큰 재검증
            String hash = TokenUtil.sha256(rawToken);
            PasswordResetTokenVO prt = PasswordResetDAO.findValidToken(hash);
            if (prt == null || !mbIdx.equals(String.valueOf(prt.getMb_idx()))) {
                req.setAttribute("msg", "유효하지 않거나 만료된 토큰입니다.");
                return "/Login/reset_pw_invalid.jsp";
            }

            // 비밀번호 해싱(BCrypt)
            // BCrypt.hashpw(plainPassword, BCrypt.gensalt()) → 비밀번호 해시 생성
            String bcrypt = BCrypt.hashpw(newPw, BCrypt.gensalt(12));

            // 멤버 비밀번호 업데이트 (MembersDAO에 구현)
            int updated = MembersDAO.updatePasswordHash(mbIdx, bcrypt);
            if (updated <= 0) {
                req.setAttribute("msg", "비밀번호 변경에 실패했습니다.");
                req.setAttribute("token", rawToken);
                req.setAttribute("mb_idx", mbIdx);
                return "/Login/reset_pw_form.jsp";
            }

            // 토큰 소각
            PasswordResetDAO.markUsed(prt.getPrt_id());
            // (선택) 동일 회원의 다른 유효 토큰도 무효화
            PasswordResetDAO.invalidateOld(mbIdx);

            return "/Login/reset_pw_done.jsp";
        } catch (Exception e) {
            req.setAttribute("msg", "처리 중 오류가 발생했습니다.");
            return "/Login/reset_pw_invalid.jsp";
        }
    }
}