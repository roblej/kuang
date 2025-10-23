package editor.action.admin;

import editor.action.Action;
import editor.dao.AdminDAO;
import editor.dao.MembersDAO;
import editor.dao.ProductsDAO;
import mybatis.vo.AdminVO;
import mybatis.vo.ProductsVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class AdminLoginAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String viewPath = null;

        // GET 보호: 인증 로직을 태우지 말고 로그인 폼으로 보냄
        if (!"POST".equalsIgnoreCase(request.getMethod())) {
            return "Controller?type=admin"; // ShowAdminLoginAction
        }

        String id = request.getParameter("adminId");
        String pw = request.getParameter("adminPw");

        // DB
        AdminDAO dao = new AdminDAO();
        AdminVO vo = dao.login(id, pw);

        // 유효성 검사
        if (vo == null) {
            // 로그인 실패
            request.setAttribute("error", "아이디 또는 비밀번호가 틀렸습니다.");
            return "/admin/Admin_Login.jsp";
        }

        // ================= 로그인 성공했을떄==============
        // 세션 재발급(세션 고정화 방지)
        HttpSession old = request.getSession(false);
        if (old != null) old.invalidate();
        HttpSession session = request.getSession(true);

        // 필터에서 사용할 세션 키 저장
        session.setAttribute("admin", vo);                // 전체 VO
        session.setAttribute("ad_idx", vo.getAd_idx());   // 문자열/숫자 상관없이 그대로
        session.setAttribute("ad_rank", vo.getAd_rank()); // 1이면 관리자, 0은 판매자

        // 세션 타임아웃 설정

        //이건 혹시몰라서 남겨두는 주석
//        System.out.println("ADMIN? " + session.getAttribute("admin"));
//        System.out.println("ad_idx=" + session.getAttribute("ad_idx"));
//        System.out.println("ad_rank=" + session.getAttribute("ad_rank"));


        session.setMaxInactiveInterval(60 * 60); // 1시간

        //  권한 분기
        if ("1".equals(vo.getAd_rank())) {
            // 관리자
            int mem_cnt = MembersDAO.countAllMembers();
            int rm_cnt  = MembersDAO.countRecentMembers();
            int totalPrice = ProductsDAO.TotalPrice();

            request.setAttribute("mem_cnt", mem_cnt);
            request.setAttribute("rm_cnt", rm_cnt);
            request.setAttribute("totalPrice", totalPrice);
            request.setAttribute("contentPage", "/admin/Admin_dashboard.jsp"); // 대시보드 본문

            viewPath = "/template/Admin_template.jsp";
        } else if ("0".equals(vo.getAd_rank())) {
            // 판매자
            request.setAttribute("contentPage", "/admin/seller_main.jsp");
            viewPath = "Controller?type=sellerDashboard";
        } else {
            // 정의되지 않은 랭크 들어왔을때도 막아버림
            session.invalidate();
            request.setAttribute("error", "권한이 없습니다.");
            viewPath = "/admin/Admin_Login.jsp";
        }

        return viewPath;
    }
}