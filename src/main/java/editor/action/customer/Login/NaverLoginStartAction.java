package editor.action.customer.Login;

import editor.action.Action;
import editor.util.SimpleEnvLoader;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.UUID;

/**
 * NaverLoginStartAction 클래스는 네이버 OAuth 2.0 로그인 프로세스를 시작하는 Action입니다.
 * 사용자를 네이버 인증 페이지로 리다이렉트하는 역할을 수행합니다.
 */
public class NaverLoginStartAction implements Action {

    // 네이버 개발자 센터에서 발급받은 클라이언트 ID
    private static final String CLIENT_ID = SimpleEnvLoader.getEnv("NAVER_CLIENT_ID");
    // 네이버 개발자 센터에 등록된 리다이렉트 URI
    private static final String REDIRECT_URI = SimpleEnvLoader.getEnv("NAVER_REDIRECT_URI");
    // 네이버 인증을 위한 기본 URL
    private static final String NAVER_AUTH_URL = "https://nid.naver.com/oauth2.0/authorize";

    /**
     * HTTP 요청을 처리하여 사용자를 네이버 인증 페이지로 리다이렉트합니다.
     * @param request HttpServletRequest 객체, 클라이언트 요청 정보 포함
     * @param response HttpServletResponse 객체, 서버 응답 정보 제어
     * @return 리다이렉트 후 빈 문자열을 반환
     */
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        try {
            // CSRF 공격 방지를 위한 state 값 생성
            // 이 값은 세션에 저장되며, 콜백 처리 시에 검증에 사용됩니다.
            String state = UUID.randomUUID().toString();
            HttpSession session = request.getSession();
            session.setAttribute("naver_state", state);

            // 네이버 인증 URL 생성
            String naverAuthUrl = NAVER_AUTH_URL +
                    "?response_type=code" + // 인증 방식 지정
                    "&client_id=" + CLIENT_ID +
                    "&redirect_uri=" + REDIRECT_URI +
                    "&state=" + state; // CSRF 방지용 state 값 포함

            // 생성된 URL로 사용자 리다이렉트
            response.sendRedirect(naverAuthUrl);

            // 리다이렉트 후에는 JSP 페이지로 이동할 필요가 없으므로 빈 문자열을 반환합니다.
            return "";
        } catch (Exception e) {
            e.printStackTrace();
            return "error.jsp";
        }
    }
}
