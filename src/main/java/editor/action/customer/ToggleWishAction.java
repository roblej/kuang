
package editor.action.customer;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import editor.action.Action;
import editor.dao.WishlistDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;

public class ToggleWishAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        Gson gson = new Gson();
        JsonObject jsonResponse = new JsonObject();

        try {
            // 요청 본문에서 JSON 데이터 읽기
            StringBuilder sb = new StringBuilder();
            BufferedReader reader = request.getReader();
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }

            // JSON 파싱
            JsonObject wishData = gson.fromJson(sb.toString(), JsonObject.class);
            String productId = wishData.get("wi_pd_idx").getAsString();
            String memberId = wishData.get("wi_mb_idx").getAsString();

//            System.out.println(memberId+productId);
            // 찜 서비스 로직 호출 (추가/삭제 처리 후, 현재 찜 상태 반환)
//            boolean isNowWished = WishlistDAO.toggleWish(memberId, productId);

//            토글+ 카운트까지 동기화
            WishlistDAO.ToggleResult r =
                    WishlistDAO.toggleWishAndUpdateCount(memberId, productId);
            // 성공 응답 JSON 생성
            jsonResponse.addProperty("status", "success");
            jsonResponse.addProperty("wished", r.wished);//true일떄 찜 추가
            jsonResponse.addProperty("zzimCount", r.wishCount);//현재 찜수
            response.getWriter().write(gson.toJson(jsonResponse));

        } catch (Exception e) {
            // 오류 발생 시 에러 응답
            e.printStackTrace(); // 서버 로그에 에러 기록
            jsonResponse.addProperty("status", "error");
            jsonResponse.addProperty("message", "찜 처리 중 서버 오류가 발생했습니다.");
            try {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                response.getWriter().write(gson.toJson(jsonResponse));
            } catch (IOException ioException) {
                ioException.printStackTrace();
            }
        }

        // 이 Action은 JSP로 포워딩하지 않으므로, 컨트롤러의 리다이렉트를 방지하기 위해 빈 문자열을 반환합니다.
        return "";
    }
}
