package editor.action.customer.mypage;

import com.google.gson.Gson;
import editor.action.Action;
import editor.dao.MyPageDAO;
import mybatis.vo.CommVO;
import mybatis.vo.RecommVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.List;

public class MyQnAAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        String mb_idx = (String) session.getAttribute("mb_idx");

        // 로그인 체크
        if (mb_idx == null) {
            return "redirect:Controller?type=login";
        }

        // 1) 내 문의 내역 조회 (null-safe)
        List<CommVO> list  = MyPageDAO.my_QnA(mb_idx);
        List<CommVO> list2 = MyPageDAO.my_QnA2(mb_idx);
        if (list  == null) list  = new ArrayList<>();
        if (list2 == null) list2 = new ArrayList<>();

        // 2) 공개/비공개 텍스트 치환
        for (CommVO vo : list) {
            String status = vo.getCm_visible();
            if ("0".equals(status)) vo.setCm_visible("비공개");
            else if ("1".equals(status)) vo.setCm_visible("공개");
        }
        for (CommVO vo : list2) {
            String status = vo.getCm_visible();
            if ("0".equals(status)) vo.setCm_visible("비공개");
            else if ("1".equals(status)) vo.setCm_visible("공개");
        }

        // 3) 답변 매칭
        List<String> cmIdxList = new ArrayList<>();
        for (CommVO vo : list)  cmIdxList.add(vo.getCm_idx());
        for (CommVO vo : list2) cmIdxList.add(vo.getCm_idx());

        List<RecommVO> recommentList = cmIdxList.isEmpty()
                ? new ArrayList<>()
                : MyPageDAO.get_recomm(cmIdxList);
        if (recommentList == null) recommentList = new ArrayList<>();

        for (CommVO vo : list) {
            List<RecommVO> answers = new ArrayList<>();
            for (RecommVO r : recommentList) {
                if (vo.getCm_idx().equals(r.getRc_cm_idx())) answers.add(r);
            }
            vo.setAnswers(answers);
        }
        for (CommVO vo : list2) {
            List<RecommVO> answers = new ArrayList<>();
            for (RecommVO r : recommentList) {
                if (vo.getCm_idx().equals(r.getRc_cm_idx())) answers.add(r);
            }
            vo.setAnswers(answers);
        }

        // 4) JSON 직렬화
        Gson gson = new Gson();
        String productQnAListJson = gson.toJson(list);
        String generalQnAListJson = gson.toJson(list2);

        // 5) JSP로 전달 (JSP에서 escapeXml="false"로 바로 주입)
        request.setAttribute("productQnAListJson", productQnAListJson);
        request.setAttribute("generalQnAListJson", generalQnAListJson);

        return "MyPage/MyQnA.jsp";
    }
}
