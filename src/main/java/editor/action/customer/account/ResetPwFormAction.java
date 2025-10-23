package editor.action.customer.account;

import editor.action.Action;
import editor.dao.PasswordResetDAO;
import editor.util.TokenUtil;
import mybatis.vo.PasswordResetTokenVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.net.URLDecoder;
import java.io.UnsupportedEncodingException;
import java.util.Map;

public class ResetPwFormAction implements Action {
    @Override
    public String execute(HttpServletRequest req, HttpServletResponse res) {

        try {
            // 요청 파라미터에서 'token' 값을 받아옴.
            String raw = req.getParameter("token");
            // 토큰이 없거나 비어있으면 에러 메시지 세팅하고 실패 페이지로 보냄.
            if (raw == null || raw.trim().isEmpty()) {
                req.setAttribute("msg", "토큰이 없음.");
                return "/Login/reset_pw_invalid.jsp";
            }

            // 토큰을 URL 디코딩함.
            try {
                raw = URLDecoder.decode(raw, "UTF-8");
            } catch (UnsupportedEncodingException e) {
                // UTF-8 지원 안 하면 에러 메시지 담고 실패 페이지로 보냄.
                req.setAttribute("msg", "토큰 디코딩 중 오류가 발생했음.");
                return "/Login/reset_pw_invalid.jsp";
            }

            // 원본 토큰을 SHA-256으로 해시화해서 DB에 저장된 해시값과 비교할 준비함.
            String hash = TokenUtil.sha256(raw);
            // 해시값으로 유효한 토큰 정보가 있는지 DB에서 찾아옴.
            PasswordResetTokenVO prt = PasswordResetDAO.findValidToken(hash);
            // 토큰이 DB에 없거나 이미 만료됐으면 에러 메시지 세팅하고 실패 페이지로 보냄.
            if (prt == null) {
                req.setAttribute("msg", "유효하지 않거나 만료된 토큰임.");
                return "/Login/reset_pw_invalid.jsp";
            }
            // 디버깅을 위해 토큰 관련 정보들을 출력함.
            System.out.println("[form] rawParam=" + req.getParameter("token"));
            System.out.println("[form] rawDecoded=" + raw);
            System.out.println("[form] hash=" + hash);
            // 원본 토큰(RAW)을 JSP 폼으로 넘기기 위해 request 속성에 저장함.
            req.setAttribute("token", raw);

            // DAO에서 반환된 VO 객체에서 회원 인덱스(mb_idx)를 가져와서 request 속성에 저장함.
            String mbIdx = String.valueOf(prt.getMb_idx());
            req.setAttribute("mb_idx", mbIdx);

            // 모든 검증을 통과했으므로 비밀번호 재설정 폼 페이지로 이동시킴.
            return "/Login/reset_pw_form.jsp";
        } catch (Exception e) {
            // 어떤 예외든 발생하면 오류 메시지 세팅하고 실패 페이지로 보냄.
            req.setAttribute("msg", "토큰 확인 중 오류가 발생했음.");
            return "/Login/reset_pw_invalid.jsp";
        }
    }
}
