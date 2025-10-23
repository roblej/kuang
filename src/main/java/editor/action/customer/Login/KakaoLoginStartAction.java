package editor.action.customer.Login;

import editor.action.Action;
import editor.util.SimpleEnvLoader;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * 카카오 로그인 시작 액션
 * - 사용자가 "카카오 로그인" 버튼을 클릭하면 호출됨
 * - 카카오 인증 서버(kauth.kakao.com)로 리다이렉트 시켜서
 *   OAuth2 인증 과정을 시작하게 함
 */
public class KakaoLoginStartAction implements Action {

    // 카카오 Developers에서 발급받은 REST API 키 (클라이언트 ID)
    private static final String CLIENT_ID = SimpleEnvLoader.getEnv("KAKAO_CLIENT_ID");

    // 카카오 인증 후, 카카오 서버가 결과를 전달해 줄 리다이렉트 URI
    // → 여기서는 우리 프로젝트의 Controller로 돌아오도록 설정
    private static final String REDIRECT_URI = SimpleEnvLoader.getEnv("KAKAO_REDIRECT_URI");

    // 카카오 OAuth 인증 서버 URL
    private static final String KAKAO_AUTH_URL = "https://kauth.kakao.com/oauth/authorize";

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // 카카오 인증 서버로 요청할 URL 생성
        // - response_type=code : 인증 후 인가 코드(code)를 받기 위함
        // - client_id : 발급받은 REST API 키
        // - redirect_uri : 카카오가 인증 결과를 돌려줄 주소
        String kakaoAuthUrl = KAKAO_AUTH_URL +
                "?response_type=code" +
                "&client_id=" + CLIENT_ID +
                "&redirect_uri=" + REDIRECT_URI;

        try {
            // 클라이언트 브라우저를 카카오 인증 페이지로 리다이렉트
            response.sendRedirect(kakaoAuthUrl);

            // 리다이렉트 후에는 JSP 같은 뷰를 따로 반환할 필요가 없음
            // 따라서 빈 문자열("") 반환 → Controller에서 뷰 이동 처리하지 않도록 함
            return "";
        } catch (Exception e) {
            // 리다이렉트 실패 시 에러 로그 출력 후 에러 페이지로 이동
            e.printStackTrace();
            return "error.jsp";
        }
    }
}