package editor.job;

import editor.dao.CouponDAO;
import org.quartz.Job;
import org.quartz.JobExecutionContext;

//생일때 발행함
//여기서 job인 org.quartz.Job 인터페이스는 Quartz 의존성을 통해 제공(pom.xml)

/*
 * 매일 생일인 회원에게 쿠폰을 발급하는 Quartz job
 * 스케줄은 QuartzInitListener 에서 설정함 즉 언제 실행할지는 QuartzInitListener여기서 정하는거
 * 여기서는 무엇을 할지 즉 DAO 호출만 정의해놓음
 */
public class IssueBirthdayCouponsJob implements Job {

    /* Quartz가 리스너에서 정해놓은 트리거 시간에 이 메서드를 호출할거임*/
    @Override
    public void execute(JobExecutionContext ctx) {
        try {
            // coupon.xml의 issueOnBirthday 쿼리를 호출
            int issued = CouponDAO.issueOnBirthday();
//            System.out.println("[Quartz] birthday issued = " + issued);//sout 나중에 체크용으로 남겨둠
        } catch (Exception e) {
            //  이코드에서 에러가 나도 웹 구동은 계속 유지되어야하기때문에 전체를 잡음
            e.printStackTrace();
        }
    }
}
