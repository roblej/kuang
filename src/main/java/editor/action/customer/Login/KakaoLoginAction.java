package editor.action.customer.Login;

import editor.action.Action;
import editor.util.SimpleEnvLoader;
import editor.dao.MembersDAO;
import mybatis.vo.MembersVO;
import org.json.JSONObject;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.net.HttpURLConnection;
import java.net.URL;

/**
 * KakaoLoginAction 클래스는 카카오 로그인 콜백 요청을 처리하는 Action입니다.
 * 카카오로부터 받은 인증 코드를 사용하여 Access Token을 발급받고,
 * 이 Access Token으로 사용자 정보를 조회하여 세션에 저장하는 역할을 수행합니다.
 */
public class KakaoLoginAction implements Action {

    // 카카오 개발자 센터에서 발급받은 REST API 키와 리다이렉트 URI를 상수로 분리
    // 실제 운영 환경에서는 별도의 설정 파일(properties 등)로 관리하는 것을 권장합니다.
    private static final String CLIENT_ID = SimpleEnvLoader.getEnv("KAKAO_CLIENT_ID");
    private static final String REDIRECT_URI = SimpleEnvLoader.getEnv("KAKAO_REDIRECT_URI");
    private static final String KAKAO_TOKEN_URL = "https://kauth.kakao.com/oauth/token";
    private static final String KAKAO_USER_INFO_URL = "https://kapi.kakao.com/v2/user/me";

    /**
     * HTTP 요청을 처리하고 응답을 생성합니다.
     * 카카오 로그인 프로세스의 핵심 로직이 구현되어 있습니다.
     * @param request HttpServletRequest 객체, 클라이언트 요청 정보 포함
     * @param response HttpServletResponse 객체, 서버 응답 정보 제어
     * @return 로그인 성공 시 이동할 JSP 페이지 경로, 실패 시 에러 페이지 경로
     */
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        // 1. 카카오로부터 받은 'code' 파라미터 받기
        // 사용자가 카카오 로그인 동의 후 리다이렉트될 때 URL 쿼리 파라미터로 전달되는 인증 코드입니다.
        String code = request.getParameter("code");
        if (code == null || code.isEmpty()) {
            System.err.println("인증 코드가 누락되었습니다.");
            // 인증 코드가 없을 경우, 비정상적인 접근으로 판단하고 에러 페이지로 이동
            return "error.jsp";
        }

        try {
            // 2. 인증 코드를 사용하여 Access Token 요청 (POST 방식)
            // Access Token은 사용자 정보에 접근할 수 있는 권한을 나타내는 키입니다.
            String accessToken = getAccessToken(code);

            // 3. Access Token을 사용하여 사용자 정보 요청 (GET 방식)
            // 발급받은 Access Token으로 카카오 서버에서 사용자 정보를 가져옵니다.
            JSONObject userJson = getUserInfo(accessToken);

            // 4. 사용자 정보 파싱 및 세션 저장
            // JSON 응답에서 카카오 고유 ID와 닉네임 정보를 추출합니다.
            String kakaoId = userJson.get("id").toString();
            String nickname = userJson.getJSONObject("properties").getString("nickname");

            String joinType = "kakao";
            HttpSession session = request.getSession();

            // 디버깅용 코드
            System.out.println("★ 카카오 닉네임 확인: " + nickname);
            System.out.println("★ 세션 저장된 닉네임: " + session.getAttribute("nickname"));

            // 5. DB에 회원 정보 존재 여부 확인
            // 카카오 고유 ID와 소셜 로그인 타입(kakao)을 사용하여 DB에 이미 가입된 회원인지 확인합니다.
            boolean isMember = MembersDAO.getInstance().checkSnsMember(kakaoId, joinType);

            if (isMember) {
                // DB에 이미 존재하는 회원이면
                // 회원 정보를 조회하여 세션에 저장하고 메인 페이지로 이동시킵니다.
                MembersVO vo = MembersDAO.getInstance().getMemberBySnsId(kakaoId);
                if (vo != null) {
                    session.setAttribute("mb_idx", vo.getMb_idx());
                    session.setAttribute("mb_name", vo.getMb_name());
                    session.setAttribute("join_type", vo.getJoin_type());
                    session.setAttribute("mb_email", vo.getMb_email());
                    session.setAttribute("mb_phone", vo.getMb_phone());
                    session.setAttribute("mb_rank", vo.getMb_rank());
                    session.setAttribute("mb_birth", vo.getMb_birth());
                    session.setAttribute("sns_id", vo.getSns_id());
                    session.setAttribute("kakao_id", kakaoId);
                    session.setAttribute("nickname", nickname);
                    session.setAttribute("join_type", joinType);
                    return "/Controller?type=MainPage";
                } else {
                    // DB 조회 실패 시 에러 페이지로 이동
                    return "error.jsp";
                }
            } else {
                // DB에 없는 신규 회원이면
                // 회원가입 페이지로 이동시키기 위해 임시 정보를 세션과 요청 객체에 저장합니다.
                session.setAttribute("sns_id", kakaoId);
                session.setAttribute("nickname", nickname);
                session.setAttribute("join_type", joinType);
                request.setAttribute("sns_id", kakaoId);
                request.setAttribute("nickname", nickname);
                request.setAttribute("join_type", joinType);
                System.out.println(kakaoId);
                System.out.println(nickname);
                System.out.println(joinType);
                return "/members/MemberJoin.jsp";
            }

        } catch (Exception e) {
            // Access Token 발급, 사용자 정보 조회 등 모든 과정에서 발생하는 예외를 한 곳에서 처리합니다.
            e.printStackTrace();
            return "error.jsp";
        }
    }

    /**
     * 카카오 인증 코드를 사용하여 Access Token을 발급받는 메서드
     * @param code 카카오로부터 받은 인증 코드
     * @return 발급받은 Access Token
     * @throws Exception HTTP 통신 및 JSON 파싱 실패 시 발생
     */
    private String getAccessToken(String code) throws Exception {
        // HTTP POST 요청을 위한 바디 데이터 구성
        String body = "grant_type=authorization_code"
                + "&client_id=" + CLIENT_ID
                + "&redirect_uri=" + REDIRECT_URI
                + "&code=" + code;

        URL url = new URL(KAKAO_TOKEN_URL);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();

        conn.setRequestMethod("POST");
        conn.setDoOutput(true); // POST 요청 시 OutputStream 사용 허용
        conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded;charset=utf-8");

        // 요청 본문(body)을 전송
        try (BufferedWriter bw = new BufferedWriter(new OutputStreamWriter(conn.getOutputStream()))) {
            bw.write(body);
            bw.flush();
        }

        StringBuilder sb = new StringBuilder();
        // 응답 본문을 읽어옴
        try (BufferedReader br = new BufferedReader(new InputStreamReader(conn.getInputStream()))) {
            String line;
            while ((line = br.readLine()) != null) {
                sb.append(line);
            }
        }

        // JSON 파싱을 통해 access_token 값 추출
        JSONObject json = new JSONObject(sb.toString());
        return json.getString("access_token");
    }

    /**
     * Access Token을 사용하여 카카오 사용자 정보를 조회하는 메서드
     * @param accessToken 카카오 Access Token
     * @return 사용자 정보가 담긴 JSONObject
     * @throws Exception HTTP 통신 및 JSON 파싱 실패 시 발생
     */
    private JSONObject getUserInfo(String accessToken) throws Exception {
        URL meUrl = new URL(KAKAO_USER_INFO_URL);
        HttpURLConnection meConn = (HttpURLConnection) meUrl.openConnection();

        meConn.setRequestMethod("GET");
        // 인증을 위해 HTTP 헤더에 Access Token을 포함
        meConn.setRequestProperty("Authorization", "Bearer " + accessToken);

        StringBuilder userInfo = new StringBuilder();
        // 응답 본문을 읽어옴
        try (BufferedReader br = new BufferedReader(new InputStreamReader(meConn.getInputStream()))) {
            String userLine;
            while ((userLine = br.readLine()) != null) {
                userInfo.append(userLine);
            }
        }

        // JSON 파싱 후 JSONObject 반환
        return new JSONObject(userInfo.toString());
    }
}
