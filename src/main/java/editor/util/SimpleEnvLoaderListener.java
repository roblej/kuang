package editor.util;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;

/**
 * 애플리케이션 시작 시 .env 파일을 로드하는 리스너
 * Tomcat 시작 시 자동으로 .env 파일을 읽어서 메모리에 저장
 */
public class SimpleEnvLoaderListener implements ServletContextListener {
    
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("[SimpleEnvLoaderListener] 애플리케이션 시작 - .env 파일 로드 시작");
        SimpleEnvLoader.loadEnv();
        System.out.println("[SimpleEnvLoaderListener] .env 파일 로드 완료");
    }
    
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("[SimpleEnvLoaderListener] 애플리케이션 종료");
    }
}
