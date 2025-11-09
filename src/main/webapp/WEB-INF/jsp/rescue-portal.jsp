<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.disaster.model.*" %>
<%
    String userName = (String) session.getAttribute("userName");
    String teamId = (String) session.getAttribute("userTeamId");
    RescueTeam team = (RescueTeam) request.getAttribute("team");
    Disaster assignedDisaster = (Disaster) request.getAttribute("assignedDisaster");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rescue Portal - Disaster Management</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        <%@ include file="/WEB-INF/jsp/common/header.jsp" %>
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <div class="header-left">
            <h1><i class="fas fa-ambulance" style="color: #3b82f6;"></i> Rescue Portal</h1>
            <p>Emergency Response Team Dashboard</p>
        </div>
        <div class="header-right">
            <span class="user-name"><i class="fas fa-user-md"></i> <%= userName %> <% if (teamId != null) { %>(<%= teamId %>)<% } %></span>
            <a href="<%= request.getContextPath() %>/logout" class="btn btn-logout"><i class="fas fa-sign-out-alt"></i> Logout</a>
        </div>
    </div>

    <div class="container">
        <!-- Team Status Card -->
        <% if (team != null) { %>
        <div class="section">
            <h2><i class="fas fa-users"></i> Your Team Status</h2>
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon" style="background: #45b7d1;">
                        <i class="fas fa-id-card"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= team.getId() %></h3>
                        <p><%= team.getName() %></p>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background: #4ecdc4;">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= team.getMembers() %></h3>
                        <p>Team Members</p>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background: <%= getStatusColor(team.getStatus()) %>;">
                        <i class="fas fa-circle"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= team.getStatus() %></h3>
                        <p>Current Status</p>
                    </div>
                </div>
            </div>
        </div>

        <!-- Assigned Mission -->
        <% if (assignedDisaster != null) { %>
        <div class="section">
            <h2><i class="fas fa-tasks"></i> Assigned Mission</h2>
            <div class="alert alert-danger" style="background: #fee; border-color: #fcc;">
                <strong><i class="fas fa-exclamation-triangle"></i> ACTIVE MISSION</strong><br>
                <strong><%= assignedDisaster.getType() %></strong> at <strong><%= assignedDisaster.getLocation() %></strong>
            </div>
            
            <div style="background: white; padding: 1.5rem; border-radius: 0.5rem; box-shadow: 0 1px 3px rgba(0,0,0,0.1); margin-bottom: 1.25rem;">
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1rem; margin-bottom: 1rem;">
                    <div>
                        <strong style="color: #6b7280;">Type:</strong><br>
                        <span class="badge badge-warning" style="font-size: 1rem; margin-top: 0.25rem;"><%= assignedDisaster.getType() %></span>
                    </div>
                    <div>
                        <strong style="color: #6b7280;">Severity:</strong><br>
                        <span class="badge badge-<%= assignedDisaster.getSeverity().toLowerCase() %>" style="font-size: 1rem; margin-top: 0.25rem;"><%= assignedDisaster.getSeverity() %></span>
                    </div>
                    <div>
                        <strong style="color: #6b7280;">Status:</strong><br>
                        <span style="font-size: 1rem; margin-top: 0.25rem;"><%= assignedDisaster.getStatus() %></span>
                    </div>
                    <div>
                        <strong style="color: #6b7280;">Affected People:</strong><br>
                        <span style="font-size: 1.25rem; margin-top: 0.25rem; color: #ef4444;"><%= assignedDisaster.getAffectedPeople() %></span>
                    </div>
                </div>
                
                <div style="margin-bottom: 1rem;">
                    <strong style="color: #6b7280;">Location:</strong><br>
                    <span style="font-size: 1rem;"><%= assignedDisaster.getLocation() %></span><br>
                    <span style="color: #6b7280; font-size: 0.875rem;">
                        <i class="fas fa-map-marker-alt"></i> 
                        <%= String.format("%.6f", assignedDisaster.getLatitude()) %>, 
                        <%= String.format("%.6f", assignedDisaster.getLongitude()) %>
                    </span>
                </div>
                
                <div style="margin-bottom: 1rem;">
                    <strong style="color: #6b7280;">Description:</strong><br>
                    <p style="margin-top: 0.5rem;"><%= assignedDisaster.getDescription() %></p>
                </div>

                <!-- Navigate Button -->
                <button class="btn btn-primary" onclick="navigateToDisaster(<%= assignedDisaster.getLatitude() %>, <%= assignedDisaster.getLongitude() %>)" style="width: 100%; padding: 1rem; font-size: 1.1rem;">
                    <i class="fas fa-directions"></i> Navigate to Disaster Location
                </button>
            </div>

            <!-- Status Update Buttons -->
            <h3 style="margin-bottom: 1rem;"><i class="fas fa-tasks"></i> Update Mission Status</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 0.75rem;">
                <% String currentStatus = team.getStatus(); %>
                
                <% if (!"ASSIGNED".equals(currentStatus)) { %>
                <button class="btn btn-secondary" onclick="updateTeamStatus('ASSIGNED')" style="opacity: 0.6;" disabled>
                    <i class="fas fa-clipboard-check"></i> Assigned
                </button>
                <% } else { %>
                <button class="btn btn-info" style="background: #6366f1; border-color: #6366f1;">
                    <i class="fas fa-clipboard-check"></i> Assigned (Current)
                </button>
                <% } %>

                <% if ("IDLE".equals(currentStatus) || "ASSIGNED".equals(currentStatus)) { %>
                <button class="btn btn-warning" onclick="updateTeamStatus('EN_ROUTE')">
                    <i class="fas fa-route"></i> En Route
                </button>
                <% } else if ("EN_ROUTE".equals(currentStatus)) { %>
                <button class="btn btn-warning" style="background: #f59e0b; border-color: #f59e0b;">
                    <i class="fas fa-route"></i> En Route (Current)
                </button>
                <% } else { %>
                <button class="btn btn-secondary" onclick="updateTeamStatus('EN_ROUTE')" style="opacity: 0.6;">
                    <i class="fas fa-route"></i> En Route
                </button>
                <% } %>

                <% if ("EN_ROUTE".equals(currentStatus) || "ASSIGNED".equals(currentStatus)) { %>
                <button class="btn btn-primary" onclick="updateTeamStatus('ON_SITE')">
                    <i class="fas fa-map-marker-alt"></i> On Site
                </button>
                <% } else if ("ON_SITE".equals(currentStatus)) { %>
                <button class="btn btn-primary" style="background: #3b82f6; border-color: #3b82f6;">
                    <i class="fas fa-map-marker-alt"></i> On Site (Current)
                </button>
                <% } else { %>
                <button class="btn btn-secondary" onclick="updateTeamStatus('ON_SITE')" style="opacity: 0.6;">
                    <i class="fas fa-map-marker-alt"></i> On Site
                </button>
                <% } %>

                <% if ("ON_SITE".equals(currentStatus) || "EN_ROUTE".equals(currentStatus)) { %>
                <button class="btn btn-info" onclick="updateTeamStatus('IN_PROGRESS')">
                    <i class="fas fa-tasks"></i> In Progress
                </button>
                <% } else if ("IN_PROGRESS".equals(currentStatus)) { %>
                <button class="btn btn-info" style="background: #06b6d4; border-color: #06b6d4;">
                    <i class="fas fa-tasks"></i> In Progress (Current)
                </button>
                <% } else { %>
                <button class="btn btn-secondary" onclick="updateTeamStatus('IN_PROGRESS')" style="opacity: 0.6;">
                    <i class="fas fa-tasks"></i> In Progress
                </button>
                <% } %>

                <% if ("IN_PROGRESS".equals(currentStatus) || "ON_SITE".equals(currentStatus)) { %>
                <button class="btn btn-success" onclick="completeMission()">
                    <i class="fas fa-flag-checkered"></i> Complete Mission
                </button>
                <% } else { %>
                <button class="btn btn-secondary" onclick="completeMission()" style="opacity: 0.6;" disabled>
                    <i class="fas fa-flag-checkered"></i> Complete Mission
                </button>
                <% } %>
            </div>

            <!-- Mission Map -->
            <div style="margin-top: 1.5rem;">
                <h3 style="margin-bottom: 1rem;"><i class="fas fa-map"></i> Mission Location</h3>
                <div id="map" style="height: 400px; border-radius: 0.5rem; border: 1px solid var(--border);"></div>
            </div>
        </div>
        <% } else { %>
        <!-- No Mission Assigned -->
        <div class="section">
            <div class="alert alert-info">
                <strong><i class="fas fa-info-circle"></i> No Mission Assigned</strong><br>
                You currently have no active mission. Your team is marked as <strong><%= team.getStatus() %></strong>.
                <% if (!"IDLE".equals(team.getStatus())) { %>
                <br><br>
                <button class="btn btn-primary" onclick="setIdle()">
                    <i class="fas fa-check-circle"></i> Mark Team as IDLE
                </button>
                <% } %>
            </div>
        </div>
        <% } %>

        <% } else { %>
        <!-- No Team Found -->
        <div class="section">
            <div class="alert alert-danger">
                <strong><i class="fas fa-exclamation-triangle"></i> Error</strong><br>
                No team information found for your account. Please contact administrator.
            </div>
        </div>
        <% } %>
    </div>

    <script src="https://maps.googleapis.com/maps/api/js?key=AIzaSyBWak1GmJvHzfiRHKnE9_oHAzsuZtwEqrU"></script>
    <script>
        const contextPath = '<%= request.getContextPath() %>';
        const teamId = '<%= teamId != null ? teamId : "" %>';
        <% if (assignedDisaster != null) { %>
        const disaster = {
            latitude: <%= assignedDisaster.getLatitude() %>,
            longitude: <%= assignedDisaster.getLongitude() %>,
            type: '<%= assignedDisaster.getType() %>',
            location: '<%= assignedDisaster.getLocation() %>',
            severity: '<%= assignedDisaster.getSeverity() %>',
            status: '<%= assignedDisaster.getStatus() %>',
            description: '<%= assignedDisaster.getDescription().replace("'", "\\'") %>'
        };

        // Initialize map
        function initMap() {
            const map = new google.maps.Map(document.getElementById('map'), {
                center: { lat: disaster.latitude, lng: disaster.longitude },
                zoom: 13,
                styles: [
                    {
                        featureType: 'poi',
                        elementType: 'labels',
                        stylers: [{ visibility: 'off' }]
                    }
                ]
            });

            // Add marker for disaster
            const marker = new google.maps.Marker({
                position: { lat: disaster.latitude, lng: disaster.longitude },
                map: map,
                title: disaster.type + ' - ' + disaster.location,
                icon: {
                    url: 'http://maps.google.com/mapfiles/ms/icons/' + getSeverityColor(disaster.severity) + '-dot.png'
                }
            });

            const infowindow = new google.maps.InfoWindow({
                content: '<div style="padding: 0.5rem;">' +
                         '<strong style="font-size: 1.1rem;">' + disaster.type + '</strong><br>' +
                         '<strong>Location:</strong> ' + disaster.location + '<br>' +
                         '<strong>Severity:</strong> <span style="color: ' + getSeverityTextColor(disaster.severity) + ';">' + disaster.severity + '</span><br>' +
                         '<strong>Status:</strong> ' + disaster.status + '<br>' +
                         '<strong>Description:</strong> ' + disaster.description + '</div>'
            });

            marker.addListener('click', function() {
                infowindow.open(map, marker);
            });

            // Open by default
            infowindow.open(map, marker);
        }

        function getSeverityColor(severity) {
            switch(severity) {
                case 'Critical': return 'red';
                case 'High': return 'orange';
                case 'Medium': return 'blue';
                case 'Low': return 'green';
                default: return 'blue';
            }
        }

        function getSeverityTextColor(severity) {
            switch(severity) {
                case 'Critical': return '#dc2626';
                case 'High': return '#f97316';
                case 'Medium': return '#3b82f6';
                case 'Low': return '#10b981';
                default: return '#3b82f6';
            }
        }

        // Initialize map on load
        window.onload = function() {
            initMap();
        };
        <% } %>

        function navigateToDisaster(lat, lng) {
            // Open Google Maps in new tab with coordinates
            const url = `https://www.google.com/maps/search/?api=1&query=${lat},${lng}`;
            window.open(url, '_blank');
        }

        function updateTeamStatus(status) {
            if (!teamId) {
                alert('No team ID found');
                return;
            }

            if (!confirm('Update team status to: ' + status + '?')) {
                return;
            }

            const formData = new URLSearchParams();
            formData.append('action', 'updateStatus');
            formData.append('teamId', teamId);
            formData.append('status', status);

            fetch(contextPath + '/api/rescue-teams', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Team status updated to: ' + status);
                    location.reload();
                } else {
                    alert('Error: ' + (data.error || data.message));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to update status');
            });
        }

        function completeMission() {
            if (!teamId) {
                alert('No team ID found');
                return;
            }

            if (!confirm('Mark mission as COMPLETED and set team to IDLE?')) {
                return;
            }

            const formData = new URLSearchParams();
            formData.append('action', 'completeMission');
            formData.append('teamId', teamId);

            fetch(contextPath + '/api/rescue-teams', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Mission completed! Team is now IDLE and available for new assignments.');
                    location.reload();
                } else {
                    alert('Error: ' + (data.error || data.message));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to complete mission');
            });
        }

        function setIdle() {
            updateTeamStatus('IDLE');
        }
    </script>
</body>
</html>
<%!
    private String getStatusColor(String status) {
        if (status == null) return "#6b7280";
        switch(status) {
            case "IDLE": return "#10b981";
            case "ASSIGNED": return "#6366f1";
            case "EN_ROUTE": return "#f59e0b";
            case "ON_SITE": return "#3b82f6";
            case "IN_PROGRESS": return "#06b6d4";
            case "COMPLETED": return "#10b981";
            default: return "#6b7280";
        }
    }
%>
