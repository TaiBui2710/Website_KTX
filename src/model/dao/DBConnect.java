package model.dao;

import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.security.CodeSource;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Properties;

public class DBConnect {
    private static final String DEFAULT_URL = "jdbc:mysql://localhost:3306/dormitory?characterEncoding=UTF-8";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASS = "";

    private static final String DB_URL;
    private static final String DB_USER;
    private static final String DB_PASS;

    static {
        String url = DEFAULT_URL;
        String user = DEFAULT_USER;
        String password = DEFAULT_PASS;

        Properties props = loadLocalProperties();
        if (props != null) {
            String propUrl = props.getProperty("db.url");
            if (propUrl != null && !propUrl.trim().isEmpty()) url = propUrl.trim();
            String propUser = props.getProperty("db.user");
            if (propUser != null && !propUser.trim().isEmpty()) user = propUser.trim();
            if (props.containsKey("db.password")) password = props.getProperty("db.password");
        }

        String envUrl = System.getenv("DB_URL");
        if (envUrl != null && !envUrl.trim().isEmpty()) url = envUrl.trim();
        String envUser = System.getenv("DB_USER");
        if (envUser != null && !envUser.trim().isEmpty()) user = envUser.trim();
        String envPass = System.getenv("DB_PASS");
        if (envPass != null) password = envPass;

        DB_URL = url;
        DB_USER = user;
        DB_PASS = password;
    }

    private static Properties loadLocalProperties() {
        File localFile = findWebInfPropertiesFile();
        if (localFile != null && localFile.isFile()) {
            try (InputStreamReader reader = new InputStreamReader(new FileInputStream(localFile), StandardCharsets.UTF_8)) {
                Properties props = new Properties();
                props.load(reader);
                return props;
            } catch (Exception e) {
                System.err.println("[DBConnect] Failed to load " + localFile.getAbsolutePath() + ": " + e.getMessage());
                return null;
            }
        }
        try (InputStream in = DBConnect.class.getResourceAsStream("/db.local.properties")) {
            if (in == null) return null;
            try (InputStreamReader reader = new InputStreamReader(in, StandardCharsets.UTF_8)) {
                Properties props = new Properties();
                props.load(reader);
                return props;
            }
        } catch (Exception e) {
            System.err.println("[DBConnect] Failed to load classpath db.local.properties: " + e.getMessage());
            return null;
        }
    }

    private static File findWebInfPropertiesFile() {
        try {
            CodeSource codeSource = DBConnect.class.getProtectionDomain().getCodeSource();
            if (codeSource == null || codeSource.getLocation() == null) return null;
            File location = new File(codeSource.getLocation().toURI());
            File baseDir = location.isDirectory() ? location : location.getParentFile();
            File webInf = baseDir == null ? null : baseDir.getParentFile();
            return webInf == null ? null : new File(webInf, "db.local.properties");
        } catch (Exception e) {
            return null;
        }
    }

    public static Connection getConnection() throws Exception
    {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    }

    public static void setParams(PreparedStatement pst, Object... params) throws SQLException
    {
        for(int i = 0; i < params.length; i++)
            pst.setObject(i + 1, params[i]);
    }

    public static int executeUpdate(String sql,Object... params)
    {
        int ketqua = -1;
        try(Connection conn = getConnection())
        {
            PreparedStatement pst = conn.prepareStatement(sql);
            setParams(pst,params);
            ketqua = pst.executeUpdate();
        }catch (Exception e)
        {
            e.printStackTrace();
        }
        return ketqua;
    }

    public static int count(String sql, Object... params){
        int ketqua = 0;
        try(Connection conn = getConnection())
        {
            PreparedStatement pst = conn.prepareStatement(sql);
            setParams(pst, params);
            ResultSet rs = pst.executeQuery();
            if(rs.next()) 
                ketqua = rs.getInt(1);
        }catch(Exception e)
        {
            e.printStackTrace();
        }
        return ketqua;
    }

    public static LocalDate getDate(ResultSet rs, String column) throws SQLException{
        java.sql.Date d = rs.getDate(column);
        return d == null ? null : d.toLocalDate();
    }

    public static LocalDateTime getDateTime(ResultSet rs, String column) throws SQLException{
        Timestamp t = rs.getTimestamp(column);
        return t == null ? null : t.toLocalDateTime();
    }
}
