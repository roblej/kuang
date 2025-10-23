package editor.util;

import org.quartz.*;
import org.quartz.impl.StdSchedulerFactory;

import javax.servlet.ServletContext;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import java.io.InputStream;
import java.util.Properties;
import java.util.TimeZone;
import org.quartz.JobKey;
import org.quartz.TriggerKey;

public class QuartzInitListener implements ServletContextListener {
    private Scheduler scheduler; // org.quartz

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        try {
            // WEB-INF/quartz.properties 직접 로드
            //    (기본 getDefaultScheduler()는 WEB-INF/classes만 보므로
            //     action.properties처럼 WEB-INF에 둘 땐 명시 로드가 필요)
            ServletContext sc = sce.getServletContext();
            Properties props = new Properties();
            try (InputStream in = sc.getResourceAsStream("/WEB-INF/quartz.properties")) {
                if (in == null) throw new RuntimeException("WEB-INF/quartz.properties not found");
                props.load(in);
            }

            // 스케줄러 인스턴스 생성(명시 로드된 프로퍼티로 JDBCJobStore 사용)
            StdSchedulerFactory factory = new StdSchedulerFactory(props);
            scheduler = factory.getScheduler();

            // 어떤 JobStore/ThreadPool로 떴는지 확인 로그
            SchedulerMetaData md = scheduler.getMetaData();
            System.out.println("[Quartz] schedName=" + md.getSchedulerName());
            System.out.println("[Quartz] jobStore=" + md.getJobStoreClass().getName());     // 기대: JobStoreTX
            System.out.println("[Quartz] threadPool=" + md.getThreadPoolClass().getName());

            // 먼저 생일 쿠폰 발급 job/트리거 등록
            // 시간은 매일 자정 00:10
            // 테스트할 땐 주석의 매분 크론으로 잠깐 바꿔서 확인해도 됨
            // jobDetail은 job 클래스를 "무슨 이름/어떤 그룹"으로 등록할지 정의
            JobDetail birthdayJob = JobBuilder.newJob(editor.job.IssueBirthdayCouponsJob.class)
                    .withIdentity("birthdayJob", "coupon")
                    .build();

            // withIdentity: 트리거 이름/그룹 지정
            Trigger birthdayTrigger = TriggerBuilder.newTrigger()
                    .withIdentity("birthdayTrigger", "coupon")
                    // 매분 테스트용: "0 0/1 * * * ?"  (초 분 시 일 월 요일)
                    .withSchedule(
                            CronScheduleBuilder.cronSchedule("0 10 0 * * ?") // 매일 00:10 ("0 10 0 * * ?")
                                    .inTimeZone(TimeZone.getTimeZone("Asia/Seoul"))
                                    .withMisfireHandlingInstructionFireAndProceed() // 놓친 건 즉시 1회 보정 후 정상 진행
                    )
                    .build();

            // 스케줄러에 job과 trigger를 등록
//            scheduler.scheduleJob(birthdayJob, birthdayTrigger); 혹시몰라서 유효성 검사 넣기

            //미사용 만료 쿠폰 삭제 job/트리거 등록 (매일 00:20)
            JobDetail deleteJob = JobBuilder.newJob(editor.job.DeleteExpiredCouponsJob.class)
                    .withIdentity("deleteJob", "coupon")
                    .build();

            Trigger deleteTrigger = TriggerBuilder.newTrigger()
                    .withIdentity("deleteTrigger", "coupon")
                    .withSchedule(
                            CronScheduleBuilder.cronSchedule("0 20 0 * * ?") // 매일 00:20
                                    .inTimeZone(TimeZone.getTimeZone("Asia/Seoul"))
                                    .withMisfireHandlingInstructionFireAndProceed() // 놓친 건 즉시 1회 보정
                    )
                    .build();

//            scheduler.scheduleJob(deleteJob, deleteTrigger); 이것도 혹시 몰라서 유효성 검사로

            JobKey bJobKey = new JobKey("birthdayJob","coupon");
            TriggerKey bTrgKey = new TriggerKey("birthdayTrigger","coupon");
            if (!scheduler.checkExists(bJobKey)) {
                scheduler.scheduleJob(birthdayJob, birthdayTrigger);
            } else {
                scheduler.rescheduleJob(bTrgKey, birthdayTrigger);
            }

            JobKey dJobKey = new JobKey("deleteJob","coupon");
            TriggerKey dTrgKey = new TriggerKey("deleteTrigger","coupon");
            if (!scheduler.checkExists(dJobKey)) {
                scheduler.scheduleJob(deleteJob, deleteTrigger);
            } else {
                scheduler.rescheduleJob(dTrgKey, deleteTrigger);
            }
            // 스케줄러 시작
            scheduler.startDelayed(3);
//            scheduler.start();
            System.out.println("[Quartz] scheduler started"); // 확인용 로그(나중에 제거해도 됨)
        } catch (Exception e) {
            // 웹 구동 중 예외가 나도 서비스 전체 죽지 않게 로그만 남김
            e.printStackTrace();
        }
    }

    // 스케줄러 파괴자!!!!!!!!!!!!
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // 톰캣 종료할 때 아무도 모르게 이세상 누구도 모르게 점잖게 스케줄러를 중단
        try {
            if (scheduler != null)
                scheduler.shutdown(true);
        } catch (Exception ignore) {
            // 오류 개무시
        }
    }
}
