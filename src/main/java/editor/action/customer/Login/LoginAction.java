package editor.action.customer.Login;

import editor.action.Action;
import editor.dao.MembersDAO;
import mybatis.vo.MembersVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
// BCrypt for password verification
import org.mindrot.jbcrypt.BCrypt;


public class LoginAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // 1) 파라미터 안전하게 읽기
        String mb_id  = safeTrim(request.getParameter("mb_id"));
        String mb_pwd = safeTrim(request.getParameter("mb_pwd"));

        if (mb_id.isEmpty() || mb_pwd.isEmpty()) {
            request.setAttribute("loginError", "아이디/비밀번호를 입력해 주세요.");
            return "/Login/Login.jsp";
        }
        // 2) ID 로 회원 조회 (평문 비번 비교 금지)
        //    - DAO에 findByLoginId 가 없다면, 현재 프로젝트의 "아이디로 한 명 찾기" 메서드로 바꿔주세요.
        MembersVO vo = MembersDAO.getInstance().findByLoginId(mb_id);

        // 3) 로그인 검증 (BCrypt)
        boolean ok = false;

        if (vo != null) {
            // 비밀번호 해시 컬럼의 게터명은 프로젝트마다 다를 수 있습니다.
            // 예) getMb_pw() 또는 getMb_pwd()
            String hash = vo.getMb_pwd(); // <-- 필요 시 getMb_pwd() 등으로 변경
            if (hash != null && !hash.isEmpty()) {
                ok = BCrypt.checkpw(mb_pwd, hash);
            }
        }

        // 4) 상태/권한 등의 추가 검증 (mb_status)
        //   - 1: 정상 회원 → 통과
        //   - 0: 탈퇴 회원 → 로그인 불가 (사유 메시지 전달)
        //   - 2: 정지 회원 → 로그인 불가 (사유 메시지 전달)

        if (ok && vo != null) {
            int status = 1; // 기본값: 정상
            try {
                String statusStr = safeTrim(vo.getMb_status()); // 게터/타입 프로젝트에 맞게 유지
                status = Integer.parseInt(statusStr);
            } catch (Exception ignore) {
                // status 파싱 실패 시, 정상으로 간주(또는 필요 시 로그인 차단)
            }

            if (status != 1) {
                String msg;
                switch (status) {
                    case 0:
                        msg = "탈퇴한 계정입니다. 로그인할 수 없습니다.";
                        break;
                    case 2:
                        msg = "이용이 제한된 계정입니다.";
                        break;
                    default:
                        msg = "로그인이 제한된 계정 상태입니다.";
                        break;
                }
                // JSP에서 분기 처리할 수 있도록 코드/메시지 모두 전달
                request.setAttribute("loginErrorCode", status); // 0,2 등
                request.setAttribute("loginError", msg);
                return "/Login/Login.jsp";
            }
        }

        if (ok && vo != null) {
            // 5) 세션 고정화 방지: 기존 세션 무효화 후 새 세션 발급
            HttpSession old = request.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = request.getSession(true);

            // 로그인 사용자 정보 저장 (필요한 최소 정보만 두는 것을 권장)
            session.setAttribute("mb_id", vo.getMb_id());
            session.setAttribute("mb_name", vo.getMb_name());
            session.setAttribute("mb_gender", vo.getMb_gender());
            session.setAttribute("mb_phone", vo.getMb_phone());
            session.setAttribute("mb_email", vo.getMb_email());
            session.setAttribute("mb_rank", vo.getMb_rank());
            session.setAttribute("mb_birth", vo.getMb_birth());
            session.setAttribute("mb_status", vo.getMb_status());
            session.setAttribute("mb_idx", vo.getMb_idx());


            // 로그인 성공
            return "/Controller?type=MainPage";
            // 로그인 성공 처리
        } else {
            // 로그인 실패
            request.setAttribute("mb_id", mb_id); // 사용자가 입력했던 아이디 다시 표기해주기 위해 요청객체에 담아서 전달해줌
            request.setAttribute("loginError", "아이디 또는 비밀번호가 올바르지 않습니다.");
            return "/Login/Login.jsp";
        }
    }

    private static String safeTrim(String s) {
        return s == null ? "" : s.trim();
    }
}
