<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Servlet Testing Dashboard</title>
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
            max-width: 1000px;
            margin: 0 auto;
            background: white;
            border-radius: 12px;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
            padding: 40px;
        }
        
        h1 {
            color: #2d3748;
            margin-bottom: 12px;
            font-size: 32px;
        }
        
        .subtitle {
            color: #718096;
            margin-bottom: 32px;
            font-size: 16px;
        }
        
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
            margin-left: 8px;
        }
        
        .status-success {
            background: #d1fae5;
            color: #065f46;
        }
        
        .section {
            margin-bottom: 32px;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: 600;
            color: #2d3748;
            margin-bottom: 16px;
            padding-bottom: 8px;
            border-bottom: 2px solid #e2e8f0;
        }
        
        .endpoint-list {
            display: grid;
            gap: 12px;
        }
        
        .endpoint-item {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 16px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            transition: all 0.2s ease;
        }
        
        .endpoint-item:hover {
            background: #f1f5f9;
            border-color: #cbd5e1;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }
        
        .endpoint-info {
            flex: 1;
        }
        
        .endpoint-method {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 11px;
            font-weight: 600;
            margin-right: 12px;
        }
        
        .method-get {
            background: #dbeafe;
            color: #1e40af;
        }
        
        .method-post {
            background: #d1fae5;
            color: #065f46;
        }
        
        .method-put {
            background: #fef3c7;
            color: #92400e;
        }
        
        .method-delete {
            background: #fee2e2;
            color: #991b1b;
        }
        
        .endpoint-path {
            font-family: 'Courier New', monospace;
            font-size: 14px;
            color: #475569;
        }
        
        .endpoint-desc {
            font-size: 13px;
            color: #64748b;
            margin-top: 4px;
        }
        
        .btn {
            padding: 8px 16px;
            border-radius: 6px;
            text-decoration: none;
            font-weight: 500;
            font-size: 13px;
            transition: all 0.2s ease;
            border: none;
            cursor: pointer;
            white-space: nowrap;
        }
        
        .btn-test {
            background: #667eea;
            color: white;
        }
        
        .btn-test:hover {
            background: #5568d3;
        }
        
        .btn-view {
            background: #edf2f7;
            color: #4a5568;
            margin-left: 8px;
        }
        
        .btn-view:hover {
            background: #e2e8f0;
        }
        
        .info-box {
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            border-radius: 8px;
            padding: 16px;
            margin-bottom: 24px;
        }
        
        .info-box h3 {
            color: #1e40af;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 8px;
        }
        
        .info-box p {
            color: #1e3a8a;
            font-size: 13px;
            line-height: 1.6;
        }
        
        .system-info {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
            margin-top: 24px;
        }
        
        .system-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 16px;
        }
        
        .system-card h4 {
            color: #475569;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }
        
        .system-card p {
            color: #1e293b;
            font-size: 14px;
            font-family: 'Courier New', monospace;
        }
        
        .quick-links {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            margin-top: 24px;
        }
        
        .quick-link {
            padding: 12px 20px;
            background: #667eea;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 500;
            transition: all 0.3s ease;
        }
        
        .quick-link:hover {
            background: #5568d3;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        .test-result {
            margin-top: 8px;
            padding: 8px 12px;
            border-radius: 6px;
            font-size: 12px;
            display: none;
        }
        
        .test-success {
            background: #d1fae5;
            color: #065f46;
            border: 1px solid #6ee7b7;
        }
        
        .test-error {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fca5a5;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🧪 Servlet Testing Dashboard</h1>
        <p class="subtitle">Test all servlets and verify deployment</p>
        
        <div class="info-box">
            <h3>📍 Deployment Status</h3>
            <p>
                <strong>Context Path:</strong> <%= request.getContextPath() %><br>
                <strong>Server:</strong> <%= application.getServerInfo() %><br>
                <strong>Base URL:</strong> <%= request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + request.getContextPath() %>
            </p>
        </div>
        
        <!-- Public Endpoints -->
        <div class="section">
            <div class="section-title">🌐 Public Endpoints</div>
            <div class="endpoint-list">
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-get">GET</span>
                            <span class="endpoint-path">/login</span>
                        </div>
                        <div class="endpoint-desc">Login page (displays login form)</div>
                    </div>
                    <div>
                        <a href="<%= request.getContextPath() %>/login" class="btn btn-test" target="_blank">Test</a>
                    </div>
                </div>
                
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-post">POST</span>
                            <span class="endpoint-path">/login</span>
                        </div>
                        <div class="endpoint-desc">Authenticate user (requires phone, password, role)</div>
                    </div>
                    <div>
                        <button class="btn btn-test" onclick="alert('Use the login form to test POST')">Info</button>
                    </div>
                </div>
                
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-get">GET</span>
                            <span class="endpoint-path">/test-db.jsp</span>
                        </div>
                        <div class="endpoint-desc">Database connection test</div>
                    </div>
                    <div>
                        <a href="<%= request.getContextPath() %>/test-db.jsp" class="btn btn-test" target="_blank">Test</a>
                    </div>
                </div>
                
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-get">GET</span>
                            <span class="endpoint-path">/logout</span>
                        </div>
                        <div class="endpoint-desc">Logout and destroy session</div>
                    </div>
                    <div>
                        <a href="<%= request.getContextPath() %>/logout" class="btn btn-view">Test</a>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Admin Endpoints -->
        <div class="section">
            <div class="section-title">👨‍💼 Admin Endpoints (Requires Admin Login)</div>
            <div class="endpoint-list">
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-get">GET</span>
                            <span class="endpoint-path">/admin/dashboard</span>
                        </div>
                        <div class="endpoint-desc">Admin dashboard with disaster management</div>
                    </div>
                    <div>
                        <a href="<%= request.getContextPath() %>/admin/dashboard" class="btn btn-view" target="_blank">View</a>
                    </div>
                </div>
                
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-post">POST</span>
                            <span class="endpoint-path">/api/disaster/*</span>
                        </div>
                        <div class="endpoint-desc">Create, update, delete disasters</div>
                    </div>
                    <div>
                        <span class="btn btn-view">Via Dashboard</span>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Rescue Team Endpoints -->
        <div class="section">
            <div class="section-title">🚑 Rescue Team Endpoints (Requires Rescue Login)</div>
            <div class="endpoint-list">
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-get">GET</span>
                            <span class="endpoint-path">/rescue/portal</span>
                        </div>
                        <div class="endpoint-desc">Rescue team portal with mission details</div>
                    </div>
                    <div>
                        <a href="<%= request.getContextPath() %>/rescue/portal" class="btn btn-view" target="_blank">View</a>
                    </div>
                </div>
                
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-put">PUT</span>
                            <span class="endpoint-path">/api/rescue-team/*</span>
                        </div>
                        <div class="endpoint-desc">Update team status and location</div>
                    </div>
                    <div>
                        <span class="btn btn-view">Via Portal</span>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Citizen Endpoints -->
        <div class="section">
            <div class="section-title">👥 Citizen Endpoints (Requires Citizen Login)</div>
            <div class="endpoint-list">
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-get">GET</span>
                            <span class="endpoint-path">/citizen/portal</span>
                        </div>
                        <div class="endpoint-desc">Citizen portal with help requests and alerts</div>
                    </div>
                    <div>
                        <a href="<%= request.getContextPath() %>/citizen/portal" class="btn btn-view" target="_blank">View</a>
                    </div>
                </div>
                
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-post">POST</span>
                            <span class="endpoint-path">/api/help-request/*</span>
                        </div>
                        <div class="endpoint-desc">Submit and manage help requests</div>
                    </div>
                    <div>
                        <span class="btn btn-view">Via Portal</span>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Location Update -->
        <div class="section">
            <div class="section-title">📍 Location Services</div>
            <div class="endpoint-list">
                <div class="endpoint-item">
                    <div class="endpoint-info">
                        <div>
                            <span class="endpoint-method method-post">POST</span>
                            <span class="endpoint-path">/api/location/update</span>
                        </div>
                        <div class="endpoint-desc">Update user GPS coordinates</div>
                    </div>
                    <div>
                        <span class="btn btn-view">Auto-updated</span>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- System Information -->
        <div class="section">
            <div class="section-title">ℹ️ System Information</div>
            <div class="system-info">
                <div class="system-card">
                    <h4>Server Info</h4>
                    <p><%= application.getServerInfo() %></p>
                </div>
                
                <div class="system-card">
                    <h4>Java Version</h4>
                    <p><%= System.getProperty("java.version") %></p>
                </div>
                
                <div class="system-card">
                    <h4>Context Path</h4>
                    <p><%= request.getContextPath() %></p>
                </div>
                
                <div class="system-card">
                    <h4>Session Active</h4>
                    <p><%= session.getAttribute("user") != null ? "Yes ✓" : "No ✗" %></p>
                </div>
            </div>
        </div>
        
        <!-- Quick Links -->
        <div class="section">
            <div class="section-title">🔗 Quick Access</div>
            <div class="quick-links">
                <a href="<%= request.getContextPath() %>/login" class="quick-link">🔐 Login Page</a>
                <a href="<%= request.getContextPath() %>/test-db.jsp" class="quick-link">🗄️ Test Database</a>
                <a href="<%= request.getContextPath() %>/admin/dashboard" class="quick-link">👨‍💼 Admin Dashboard</a>
                <a href="<%= request.getContextPath() %>/rescue/portal" class="quick-link">🚑 Rescue Portal</a>
                <a href="<%= request.getContextPath() %>/citizen/portal" class="quick-link">👥 Citizen Portal</a>
            </div>
        </div>
        
        <div style="margin-top: 32px; padding-top: 32px; border-top: 1px solid #e2e8f0; color: #718096; font-size: 14px; text-align: center;">
            <p><strong>Test Credentials:</strong></p>
            <p>Admin: +917302204871 / admin123</p>
            <p>Rescue: +919876543210 / rescue123</p>
            <p>Citizen: +919999000001 / citizen123</p>
        </div>
    </div>
</body>
</html>
