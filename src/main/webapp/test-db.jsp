<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.disaster.util.DatabaseUtil" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.DatabaseMetaData" %>
<%@ page import="java.sql.ResultSet" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Database Connection Test</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 40px 20px;
        }
        
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            border-radius: 12px;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
            padding: 40px;
        }
        
        h1 {
            color: #2d3748;
            margin-bottom: 24px;
            font-size: 28px;
        }
        
        .status-box {
            padding: 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            border-left: 4px solid;
        }
        
        .success {
            background: #f0fdf4;
            border-color: #22c55e;
            color: #166534;
        }
        
        .error {
            background: #fef2f2;
            border-color: #ef4444;
            color: #991b1b;
        }
        
        .info-box {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 16px;
            margin-bottom: 20px;
        }
        
        .info-box h3 {
            color: #475569;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 12px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .info-row {
            display: flex;
            padding: 8px 0;
            border-bottom: 1px solid #e2e8f0;
        }
        
        .info-row:last-child {
            border-bottom: none;
        }
        
        .info-label {
            font-weight: 500;
            color: #64748b;
            min-width: 180px;
        }
        
        .info-value {
            color: #1e293b;
            font-family: 'Courier New', monospace;
            font-size: 13px;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 12px;
        }
        
        th, td {
            text-align: left;
            padding: 12px;
            border-bottom: 1px solid #e2e8f0;
        }
        
        th {
            background: #f8fafc;
            color: #475569;
            font-weight: 600;
            font-size: 13px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        td {
            color: #1e293b;
            font-size: 14px;
        }
        
        tr:hover {
            background: #f8fafc;
        }
        
        .icon {
            display: inline-block;
            width: 20px;
            height: 20px;
            margin-right: 8px;
            vertical-align: middle;
        }
        
        .back-link {
            display: inline-block;
            margin-top: 24px;
            padding: 12px 24px;
            background: #667eea;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 500;
            transition: all 0.3s ease;
        }
        
        .back-link:hover {
            background: #5568d3;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        pre {
            background: #1e293b;
            color: #f1f5f9;
            padding: 16px;
            border-radius: 8px;
            overflow-x: auto;
            font-size: 13px;
            line-height: 1.6;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔍 Database Connection Test</h1>
        
        <%
            boolean connectionSuccess = false;
            String errorMessage = null;
            Connection conn = null;
            
            try {
                // Test database connection
                conn = DatabaseUtil.getConnection();
                connectionSuccess = true;
                
                // Get database metadata
                DatabaseMetaData metaData = conn.getMetaData();
        %>
        
        <div class="status-box success">
            <strong>✓ Database Connection Successful!</strong><br>
            The application can successfully connect to the MySQL database.
        </div>
        
        <div class="info-box">
            <h3>Database Information</h3>
            <div class="info-row">
                <div class="info-label">Database Product:</div>
                <div class="info-value"><%= metaData.getDatabaseProductName() %></div>
            </div>
            <div class="info-row">
                <div class="info-label">Database Version:</div>
                <div class="info-value"><%= metaData.getDatabaseProductVersion() %></div>
            </div>
            <div class="info-row">
                <div class="info-label">JDBC Driver:</div>
                <div class="info-value"><%= metaData.getDriverName() %></div>
            </div>
            <div class="info-row">
                <div class="info-label">Driver Version:</div>
                <div class="info-value"><%= metaData.getDriverVersion() %></div>
            </div>
            <div class="info-row">
                <div class="info-label">Database URL:</div>
                <div class="info-value"><%= metaData.getURL() %></div>
            </div>
            <div class="info-row">
                <div class="info-label">User Name:</div>
                <div class="info-value"><%= metaData.getUserName() %></div>
            </div>
        </div>
        
        <div class="info-box">
            <h3>Database Tables</h3>
            <table>
                <thead>
                    <tr>
                        <th>Table Name</th>
                        <th>Type</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        ResultSet tables = metaData.getTables(null, null, "%", new String[]{"TABLE"});
                        boolean hasTables = false;
                        while (tables.next()) {
                            hasTables = true;
                    %>
                    <tr>
                        <td><%= tables.getString("TABLE_NAME") %></td>
                        <td><%= tables.getString("TABLE_TYPE") %></td>
                    </tr>
                    <%
                        }
                        tables.close();
                        
                        if (!hasTables) {
                    %>
                    <tr>
                        <td colspan="2" style="text-align: center; color: #ef4444;">
                            ⚠ No tables found! Please run database/schema.sql
                        </td>
                    </tr>
                    <%
                        }
                    %>
                </tbody>
            </table>
        </div>
        
        <%
            } catch (Exception e) {
                connectionSuccess = false;
                errorMessage = e.getMessage();
        %>
        
        <div class="status-box error">
            <strong>✗ Database Connection Failed!</strong><br>
            Unable to connect to the MySQL database.
        </div>
        
        <div class="info-box">
            <h3>Error Details</h3>
            <div class="info-row">
                <div class="info-label">Error Type:</div>
                <div class="info-value"><%= e.getClass().getName() %></div>
            </div>
            <div class="info-row">
                <div class="info-label">Error Message:</div>
                <div class="info-value" style="color: #ef4444;"><%= errorMessage %></div>
            </div>
        </div>
        
        <div class="info-box">
            <h3>Troubleshooting Steps</h3>
            <ol style="margin-left: 20px; line-height: 1.8; color: #475569;">
                <li>Verify MySQL is running: <code style="background: #f1f5f9; padding: 2px 6px; border-radius: 3px;">mysql -u root -p</code></li>
                <li>Check database exists: <code style="background: #f1f5f9; padding: 2px 6px; border-radius: 3px;">SHOW DATABASES;</code></li>
                <li>Verify password in: <code style="background: #f1f5f9; padding: 2px 6px; border-radius: 3px;">src/main/java/com/disaster/util/DatabaseUtil.java</code></li>
                <li>Run schema: <code style="background: #f1f5f9; padding: 2px 6px; border-radius: 3px;">mysql -u root -p disaster_management < database/schema.sql</code></li>
            </ol>
        </div>
        
        <div class="info-box">
            <h3>Current Configuration</h3>
            <pre>Database URL: jdbc:mysql://localhost:3306/disaster_management
User: root
Password: (check DatabaseUtil.java)</pre>
        </div>
        
        <%
            } finally {
                if (conn != null) {
                    try {
                        conn.close();
                    } catch (Exception e) {
                        // Ignore
                    }
                }
            }
        %>
        
        <div class="info-box">
            <h3>System Information</h3>
            <div class="info-row">
                <div class="info-label">Server Info:</div>
                <div class="info-value"><%= application.getServerInfo() %></div>
            </div>
            <div class="info-row">
                <div class="info-label">Java Version:</div>
                <div class="info-value"><%= System.getProperty("java.version") %></div>
            </div>
            <div class="info-row">
                <div class="info-label">Context Path:</div>
                <div class="info-value"><%= request.getContextPath() %></div>
            </div>
            <div class="info-row">
                <div class="info-label">Current Time:</div>
                <div class="info-value"><%= new java.util.Date() %></div>
            </div>
        </div>
        
        <a href="<%= request.getContextPath() %>/login" class="back-link">
            ← Back to Login
        </a>
    </div>
</body>
</html>
