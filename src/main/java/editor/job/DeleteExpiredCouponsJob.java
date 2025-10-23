package editor.job;

//발행한 쿠폰이 만료 되었을때 실행함
//여기서 job인 org.quartz.Job 인터페이스는 Quartz 의존성을 통해 제공(pom.xml)

import editor.dao.CouponDAO;
import org.quartz.Job;
import org.quartz.JobExecutionContext;

/*
 * 미사용(상태=0) 쿠폰 중에서 유효기간 or 정책 기간이 지난 쿠폰을 삭제하는 Quartz job.
// * 스케줄은 QuartzInitListener 에서 설정함 즉 언제 실행할지는 QuartzInitListener여기서 정하는거
 * 여기서는 무엇을 할지 즉 DAO 호출만 정의해놓음
 */
public class DeleteExpiredCouponsJob implements Job {

    @Override
    public void execute(JobExecutionContext ctx) {
        try {
            int deleted = CouponDAO.deleteExpiredUnused();//만료기간 지난 쿠폰 삭제하는 쿼리
//            System.out.println("[Quartz] expired unused deleted = " + deleted);//나중에 체크용으로 남겨봄
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
