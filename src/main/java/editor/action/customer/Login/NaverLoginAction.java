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
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;

/**
 * NaverLoginAction 클래스는 네이버 로그인 콜백 요청을 처리합니다.
 * Access Token 발급, 사용자 정보 조회 로직이 별도의 메서드로 분리되어 있습니다.
 */
public class NaverLoginAction implements Action {

    // 네이버 개발자 센터에서 발급받은 클라이언트 ID와 시크릿
    private static final String CLIENT_ID = SimpleEnvLoader.getEnv("NAVER_CLIENT_ID");
    private static final String CLIENT_SECRET = SimpleEnvLoader.getEnv("NAVER_CLIENT_SECRET");
    // 네이버 개발자 센터에 등록된 리다이렉트 URI
    private static final String REDIRECT_URI = SimpleEnvLoader.getEnv("NAVER_REDIRECT_URI");

    /**
     * HTTP 요청을 처리하고 응답을 생성합니다.
     * Access Token 발급과 사용자 정보 조회를 담당하는 메서드를 호출하여 네이버 로그인 프로세스를 진행합니다.
     * @param request HttpServletRequest 객체, 클라이언트 요청 정보 포함
     * @param response HttpServletResponse 객체, 서버 응답 정보 제어
     * @return 로그인 성공 시 이동할 JSP 페이지 경로, 실패 시 에러 페이지 경로
     */
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        try {
            // 1. 네이버로부터 받은 'code'와 'state' 파라미터 받기
            String code = request.getParameter("code");
            String state = request.getParameter("state");

            // 2. Access Token 발급 요청
            // 별도로 분리된 메서드를 호출하여 Access Token을 얻습니다.
            String accessToken = getAccessToken(code, state);

            // 3. 사용자 정보 조회 요청
            // Access Token을 사용하여 사용자 정보를 조회합니다.
            JSONObject responseObj = getUserInfo(accessToken);

            String sns_id = responseObj.getString("id");
            String joinType = "naver";

            boolean isMember = MembersDAO.checkSnsMember(sns_id, joinType);

            HttpSession session = request.getSession();

            if (isMember) {
                // 1. DB에서 회원 정보 가져옴
                MembersVO vo = MembersDAO.getInstance().getMemberBySnsId(sns_id);

                // 2. 세션 저장 (naver로 등록된 회원일 경우)
                session.setAttribute("mb_idx", vo.getMb_idx()); // 고유식별자
                session.setAttribute("mb_name", vo.getMb_name()); // 이름
                session.setAttribute("join_type", vo.getJoin_type()); // naver
                session.setAttribute("mb_email", vo.getMb_email());
                session.setAttribute("mb_phone", vo.getMb_phone());
                session.setAttribute("mb_rank", vo.getMb_rank());
                session.setAttribute("mb_birth", vo.getMb_birth());
                session.setAttribute("sns_id", vo.getSns_id());
                session.setAttribute("nickname", vo.getMb_name()); // 필요시 닉네임 따로 저장

                return "/Controller?type=MainPage";
            } else {
                // 3. 회원가입 정보 세션 저장 (form에 hidden으로 넘기거나 사용)
                session.setAttribute("join_type", joinType);
                session.setAttribute("sns_id", sns_id);
                session.setAttribute("mb_nickname", responseObj.getString("nickname"));
                session.setAttribute("mb_email", responseObj.getString("email"));
                session.setAttribute("age", responseObj.getString("age"));
                session.setAttribute("mb_gender", responseObj.getString("gender"));
                session.setAttribute("mb_phone", responseObj.getString("mobile"));
                String birth = responseObj.getString("birthyear") + "-" + responseObj.getString("birthday");
                session.setAttribute("mb_birth", birth);

                return "/members/MemberJoin.jsp";
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "error.jsp";
        }
    }

    /**
     * 네이버 Access Token을 발급받는 메서드입니다.
     * @param code 네이버 인증 코드
     * @param state CSRF 방지 상태값
     * @return 발급된 Access Token
     * @throws Exception HTTP 요청 또는 JSON 파싱 중 오류 발생 시
     */
    private String getAccessToken(String code, String state) throws Exception {
        // 네이버 토큰 발급을 위한 URL 생성
        String tokenUrl = "https://nid.naver.com/oauth2.0/token" +
                "?grant_type=authorization_code" +
                "&client_id=" + CLIENT_ID +
                "&client_secret=" + CLIENT_SECRET +
                "&code=" + code +
                "&state=" + state;

        URL url = new URL(tokenUrl);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("GET");

        // 응답 읽기
        BufferedReader br = new BufferedReader(new InputStreamReader(conn.getInputStream()));
        StringBuilder sb = new StringBuilder();
        String line;
        while ((line = br.readLine()) != null) {
            sb.append(line);
        }
        br.close();

        // JSON 파싱 및 Access Token 반환
        JSONObject tokenJson = new JSONObject(sb.toString());
        return tokenJson.getString("access_token");
    }

    /**
     * 발급된 Access Token을 사용하여 네이버 사용자 정보를 조회하는 메서드입니다.
     * @param accessToken 네이버 Access Token
     * @return 사용자 정보가 담긴 JSONObject (response 객체)
     * @throws Exception HTTP 요청 또는 JSON 파싱 중 오류 발생 시
     */
    private JSONObject getUserInfo(String accessToken) throws Exception {
        URL meUrl = new URL("https://openapi.naver.com/v1/nid/me");
        HttpURLConnection meConn = (HttpURLConnection) meUrl.openConnection();
        meConn.setRequestMethod("GET");
        // 요청 헤더에 Access Token 포함
        meConn.setRequestProperty("Authorization", "Bearer " + accessToken);

        // 응답 읽기
        BufferedReader meBr = new BufferedReader(new InputStreamReader(meConn.getInputStream()));
        StringBuilder userInfo = new StringBuilder();
        String line;
        while ((line = meBr.readLine()) != null) {
            userInfo.append(line);
        }
        meBr.close();

        // JSON 파싱 및 사용자 정보 객체 반환
        JSONObject userJson = new JSONObject(userInfo.toString());
        return userJson.getJSONObject("response");
    }
}
