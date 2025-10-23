package editor.action.customer.Login;

import editor.action.Action;
import editor.dao.MembersDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.PrintWriter;

// Action 인터페이스를 구현하는 클래스. 아이디 중복을 확인하는 역할을 담당합니다.
public class IdCheckAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        try {
            // HTTP 요청(request)에서 "mb_id"라는 이름의 파라미터 값을 가져와서 mb_id 변수에 저장합니다.
            String mb_id = request.getParameter("mb_id");

            // MembersDAO 클래스의 싱글톤 인스턴스를 가져와 isIdExist() 메서드를 호출합니다.
            // 이 메서드는 mb_id가 데이터베이스에 이미 존재하는지 확인하고, 결과를 boolean 값으로 반환합니다.
            boolean exists = MembersDAO.getInstance().isIdExist(mb_id);

            // 클라이언트(브라우저)로 보낼 응답(response)의 콘텐츠 타입을 설정합니다.
            // 텍스트 형식의 일반 문자열이고, 한글 깨짐을 방지하기 위해 UTF-8 인코딩을 지정합니다.
            response.setContentType("text/plain; charset=UTF-8");

            // 응답을 작성하기 위한 PrintWriter 객체를 가져옵니다.
            PrintWriter out = response.getWriter();

            // exists 변수의 값이 true, 즉 아이디가 이미 존재하면
            if (exists) {
                // "이미 사용 중인 아이디입니다."라는 문자열을 클라이언트에게 보냅니다.
                out.print("이미 사용 중인 아이디입니다.");
            } else { // exists가 false, 즉 아이디가 존재하지 않으면
                // "사용 가능한 아이디입니다."라는 문자열을 클라이언트에게 보냅니다.
                out.print("사용 가능한 아이디입니다.");
            }

            // PrintWriter 객체를 닫아 자원을 해제합니다.
            out.close();
        } catch (Exception e) {
            // 예외 발생 시, 예외의 상세 내용을 콘솔에 출력합니다.
            e.printStackTrace();
        }
        // 이 액션은 페이지 이동 없이 응답만 보내므로 null을 반환합니다.
        return null;
    }
}