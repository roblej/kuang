package editor.action.admin;

import editor.action.Action;
import editor.dao.BanDAO;
import editor.dao.CouponDAO;
import editor.dao.MembersDAO;
import mybatis.vo.BanVO;
import mybatis.vo.MembersVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.PrintWriter;

public class AjaxMemberUpdateAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String mb_idx = request.getParameter("mb_idx");
        String mb_rank = request.getParameter("mb_rank");
        String mb_status = request.getParameter("mb_status");

        //유효성 검사
        if (mb_idx == null || mb_rank == null || mb_status == null) {
            System.out.println("parameter 누락됨 pos:ajaxmemberupdate");
            return null;
        }

        try {
            //수정 전 기존 랭크
            int oldRank;
            try {
                oldRank =MembersDAO.getRankByIdx(Long.parseLong(mb_idx));//파싱함
            }catch (NumberFormatException ne){
                System.out.println("rank-up: mb_idx 파싱 실패: " + mb_idx);
                oldRank =-1; //-1 즉 못찾았을떄
            }

            // 기존 회원 등급/상태 수정
            int result = MembersDAO.updateRankAndStatus(mb_idx, mb_rank, mb_status);

            try {
                int newRank =Integer.parseInt(mb_rank);//rank는 짜피 0 1 2 니 int
                long mbIdxL =Long.parseLong(mb_idx);//인덱스는 bigint라 롱 으로 파싱
                //결과가 들어오고 기존 랭크도 존재하고 새로운 랭크가 더 높을때 실행
                //생각해보니 정지인얘들한테도 쿠폰 발급 필요 없음
                if ("2".equals(mb_status)){
                    //정지란 소리니 스킵
                }else if (result>0 && oldRank>=0 &&newRank>oldRank){
                    int issued = CouponDAO.issueOnRankUp(mbIdxL,newRank);
                    System.out.println("rank-up/ mb_idxL 파싱 실패: "
                            + mbIdxL + " " + oldRank + "→" + newRank + ", issued=" + issued);
                }
            }catch (NumberFormatException ne){
                System.out.println("rank-up: mb_rank/mb_idx 파싱 실패: mb_rank="
                        + mb_rank + ", mb_idx=" + mb_idx);
            }

            // 2. mb_status가 2 (정지)일 경우, 밴 테이블에도 저장
            if ("2".equals(mb_status)) {
                String ban_reason = request.getParameter("ban_reason");
                String ban_start = request.getParameter("ban_start");
                String ban_end = request.getParameter("ban_end");

                //밴 사유 시작일 끝나는 일 필수
                if (ban_reason != null && ban_start != null && ban_end != null) {
                    BanVO ban = new BanVO();
                    ban.setMb_idx(mb_idx);
                    ban.setBan_reason(ban_reason);
                    ban.setBan_start(ban_start);
                    ban.setBan_end(ban_end);

                    int banResult = BanDAO.insertBan(ban);
                    System.out.println("정지 정보 저장 결과: " + banResult);
                } else {
                    System.out.println("정지 상태인데 입력값 부족 (ban_reason, ban_start, ban_end)");
                }
            }

            // Ajax 응답 반환
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();
            out.print("OK");
            out.flush();
            out.close();

        } catch (Exception e) {
            System.out.println("회원 수정 중 예외 발생:");
            e.printStackTrace();
        }

        return null; // Ajax 응답이니 null
    }
}
