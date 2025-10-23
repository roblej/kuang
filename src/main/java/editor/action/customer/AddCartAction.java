package editor.action.customer;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import editor.action.Action;
import editor.dao.CartDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.PrintWriter;

public class AddCartAction implements Action {

    private static class AddCartReq {
        String pd_idx;
        String size;
        String color;
        Integer qty;
    }

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        response.setContentType("application/json; charset=UTF-8");
        Gson gson = new Gson();

        try (PrintWriter out = response.getWriter()) {
            // 1) 로그인 확인(세션만 신뢰)
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("mb_idx") == null) {
                JsonObject o = new JsonObject();
                o.addProperty("success", false);
                o.addProperty("message", "로그인이 필요합니다.");
                out.print(o.toString());
                return "";
            }
            int mbIdx = Integer.parseInt(String.valueOf(session.getAttribute("mb_idx")));

            // 2) JSON 바디 파싱
            StringBuilder sb = new StringBuilder();
            try (BufferedReader br = request.getReader()) {
                String line;
                while ((line = br.readLine()) != null) sb.append(line);
            }
            AddCartReq req = gson.fromJson(sb.toString(), AddCartReq.class);

            // 3) 유효성 검사
            if (req == null || req.pd_idx == null || req.size == null || req.color == null) {
                JsonObject o = new JsonObject();
                o.addProperty("success", false);
                o.addProperty("message", "요청 파라미터가 올바르지 않습니다.");
                out.print(o.toString());
                return "";
            }
            int qty = (req.qty == null || req.qty <= 0) ? 1 : req.qty;

            // 4) DB 반영 (존재하면 업데이트, 없으면 추가)
            CartDAO dao = new CartDAO();
            // exists 없으면 update 시도 → 0행이면 insert 로직을 DAO에 구현해두는 걸 추천
            // 여기선 단순히 addCartItem만 호출(중복키 제약/merge는 네 스키마에 따라 구현)
            dao.addCartItem(mbIdx, req.pd_idx, req.size, qty, req.color);

            // 5) 응답 JSON
            JsonObject o = new JsonObject();
            o.addProperty("success", true);
            o.addProperty("message", "장바구니에 담겼습니다.");
            // o.addProperty("totalItems", ...); // 원하면 합계 재계산해서 보내기
            out.print(o.toString());
            return "";

        } catch (Exception e) {
            e.printStackTrace();
            try {
                PrintWriter out = response.getWriter();
                JsonObject o = new JsonObject();
                o.addProperty("success", false);
                o.addProperty("message", "장바구니 처리 중 오류가 발생했습니다.");
                out.print(o.toString());
            } catch (Exception ignore) {}
            return "";
        }
    }
}