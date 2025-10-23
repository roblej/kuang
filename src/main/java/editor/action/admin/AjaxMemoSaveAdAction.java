package editor.action.admin;

import editor.action.Action;
import editor.dao.MemoDAO;
import mybatis.vo.AdminVO;
import mybatis.vo.MemoVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class AjaxMemoSaveAdAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String ad_idx = request.getParameter("ad_idx");
        String memo = request.getParameter("memo");
        HttpSession session = request.getSession();

        //세션에 저장된 관리자 VO꺼내옴
        AdminVO admin= (AdminVO) session.getAttribute("admin");
        if (admin == null) {
            System.out.println("세션에 관리자 정보 없음");
            return null;
        }

        // 현재 로그인한 관리자 idx를 세션에서 가져와버림
        String l_ad_idx = admin.getAd_idx();
        // 디버깅 로그

        // 유효성 검사
        if (ad_idx == null || l_ad_idx == null || memo == null || memo.trim().isEmpty()) {
            System.out.println("필수 파라미터 누락 또는 빈 값");
            return null;
        }

        // VO 구성
        MemoVO vo = new MemoVO();
        vo.setMb_idx(ad_idx);
        vo.setAd_idx(l_ad_idx);
        vo.setMemo(memo);

        // DB 저장 처리
        try {
            MemoDAO.saveMemo(vo);
            System.out.println("✅ 메모 저장 성공");
        } catch (Exception e) {
            System.out.println("Memo 저장 중 예외 발생:");
            e.printStackTrace(); // 콘솔에서 실제 예외 내용 확인 가능
        }

        return null; // AJAX 응답이므로 뷰 없음
    }
}
