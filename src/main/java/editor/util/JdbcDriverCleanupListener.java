package editor.util;

import com.mysql.cj.jdbc.AbandonedConnectionCleanupThread;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;
import java.sql.Driver;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Enumeration;

@WebListener
public class JdbcDriverCleanupListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        // 애플리케이션 시작 시 필요한 초기화 작업 (필요 시 구현)
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // 애플리케이션 종료 시 JDBC 드라이버 등록 해제
        Enumeration<Driver> drivers = DriverManager.getDrivers();
        while (drivers.hasMoreElements()) {
            Driver driver = drivers.nextElement();
            try {
                DriverManager.deregisterDriver(driver);
                sce.getServletContext().log(String.format("Deregistering JDBC driver %s", driver));
            } catch (SQLException e) {
                sce.getServletContext().log(String.format("Error deregistering JDBC driver %s", driver), e);
            }
        }

        // MySQL AbandonedConnectionCleanupThread 종료
        try {
            AbandonedConnectionCleanupThread.checkedShutdown();
            sce.getServletContext().log("MySQL AbandonedConnectionCleanupThread shutdown.");
        } catch (Exception e) {
            sce.getServletContext().log("Error shutting down MySQL AbandonedConnectionCleanupThread", e);
        }
    }
}
