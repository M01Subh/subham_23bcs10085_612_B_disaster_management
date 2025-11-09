<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.disaster.model.*" %>
<%
    String userName = (String) session.getAttribute("userName");
    List<Disaster> disasters = (List<Disaster>) request.getAttribute("disasters");
    List<HelpRequest> helpRequests = (List<HelpRequest>) request.getAttribute("helpRequests");
    List<HelpRequest> pendingRequests = (List<HelpRequest>) request.getAttribute("pendingRequests");
    List<RescueTeam> teams = (List<RescueTeam>) request.getAttribute("teams");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Disaster Management</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        <%@ include file="/WEB-INF/jsp/common/header.jsp" %>
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <div class="header-left">
            <h1><i class="fas fa-shield-alt" style="color: #3b82f6;"></i> Admin Dashboard</h1>
            <p>Disaster Management System</p>
        </div>
        <div class="header-right">
            <span class="user-name"><i class="fas fa-user-shield"></i> <%= userName %></span>
            <a href="<%= request.getContextPath() %>/logout" class="btn btn-logout"><i class="fas fa-sign-out-alt"></i> Logout</a>
        </div>
    </div>

    <div class="container">
        <!-- Statistics Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon" style="background: #ef4444;">
                    <i class="fas fa-exclamation-triangle"></i>
                </div>
                <div class="stat-info">
                    <h3><%= disasters != null ? disasters.size() : 0 %></h3>
                    <p>Total Disasters</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background: #f59e0b;">
                    <i class="fas fa-hand-holding-heart"></i>
                </div>
                <div class="stat-info">
                    <h3><%= pendingRequests != null ? pendingRequests.size() : 0 %></h3>
                    <p>Pending Help Requests</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background: #3b82f6;">
                    <i class="fas fa-users"></i>
                </div>
                <div class="stat-info">
                    <h3><%= teams != null ? teams.size() : 0 %></h3>
                    <p>Rescue Teams</p>
                </div>
            </div>
        </div>

        <!-- Action Buttons -->
        <div class="action-buttons">
            <button class="btn btn-primary" onclick="showReportDisasterModal()">
                <i class="fas fa-plus"></i> Report New Disaster
            </button>
        </div>

        <!-- Disasters Section -->
        <div class="section">
            <h2><i class="fas fa-exclamation-triangle"></i> Active Disasters</h2>
            <div id="map" style="height: 400px; border-radius: 0.5rem; margin-bottom: 1.25rem; position: relative; border: 1px solid var(--border);">
                <!-- Map Legend -->
                <div class="map-legend">
                    <h4><i class="fas fa-map-marked-alt"></i> Map Legend</h4>
                    <div class="legend-item">
                        <div class="legend-color severity-critical"></div>
                        <span class="legend-label">Critical</span>
                    </div>
                    <div class="legend-item">
                        <div class="legend-color severity-high"></div>
                        <span class="legend-label">High</span>
                    </div>
                    <div class="legend-item">
                        <div class="legend-color severity-medium"></div>
                        <span class="legend-label">Medium</span>
                    </div>
                    <div class="legend-item">
                        <div class="legend-color severity-low"></div>
                        <span class="legend-label">Low</span>
                    </div>
                </div>
            </div>
            
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Type</th>
                            <th>Location</th>
                            <th>Severity</th>
                            <th>Status</th>
                            <th>Assigned Team</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="disastersTableBody">
                        <% if (disasters != null && !disasters.isEmpty()) {
                            for (Disaster d : disasters) { %>
                                <tr>
                                    <td><%= d.getId() %></td>
                                    <td><span class="badge badge-warning"><%= d.getType() %></span></td>
                                    <td><%= d.getLocation() %></td>
                                    <td><span class="badge badge-<%= d.getSeverity().toLowerCase() %>"><%= d.getSeverity() %></span></td>
                                    <td><%= d.getStatus() %></td>
                                    <td><%= d.getAssignedTeamId() != null ? d.getAssignedTeamId() : "None" %></td>
                                    <td>
                                        <% if (d.getAssignedTeamId() == null || d.getAssignedTeamId().isEmpty()) { %>
                                            <button class="btn btn-sm btn-primary" onclick="showAssignTeamModal(<%= d.getId() %>)">
                                                Assign Team
                                            </button>
                                        <% } else { %>
                                            <span class="badge badge-success">Team Assigned</span>
                                        <% } %>
                                    </td>
                                </tr>
                        <%  }
                        } else { %>
                            <tr><td colspan="7" style="text-align: center;">No disasters reported</td></tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Help Requests Section -->
        <div class="section">
            <h2><i class="fas fa-hand-holding-heart"></i> Pending Help Requests</h2>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Phone</th>
                            <th>Location</th>
                            <th>Description</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="helpRequestsTableBody">
                        <% if (pendingRequests != null && !pendingRequests.isEmpty()) {
                            for (HelpRequest hr : pendingRequests) { %>
                                <tr>
                                    <td><%= hr.getId() %></td>
                                    <td><%= hr.getCitizenName() %></td>
                                    <td><%= hr.getPhone() %></td>
                                    <td><%= hr.getLocation() %></td>
                                    <td><%= hr.getDescription() %></td>
                                    <td><span class="badge badge-warning"><%= hr.getStatus() %></span></td>
                                    <td>
                                        <button class="btn btn-sm btn-success" onclick="resolveRequest(<%= hr.getId() %>)">
                                            Resolve
                                        </button>
                                    </td>
                                </tr>
                        <%  }
                        } else { %>
                            <tr><td colspan="7" style="text-align: center;">No pending requests</td></tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Rescue Teams Section -->
        <div class="section">
            <h2><i class="fas fa-users"></i> Rescue Teams Status</h2>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Team ID</th>
                            <th>Name</th>
                            <th>Members</th>
                            <th>Location</th>
                            <th>Status</th>
                            <th>Contact</th>
                        </tr>
                    </thead>
                    <tbody id="teamsTableBody">
                        <% if (teams != null && !teams.isEmpty()) {
                            for (RescueTeam team : teams) { %>
                                <tr>
                                    <td><%= team.getId() %></td>
                                    <td><%= team.getName() %></td>
                                    <td><%= team.getMembers() %></td>
                                    <td><%= team.getLocation() %></td>
                                    <td>
                                        <% 
                                        String teamStatus = team.getStatus();
                                        String badgeClass = "info";
                                        if (teamStatus != null && teamStatus.toUpperCase().equals("IDLE") && (team.getAssignedDisasterId() == null || team.getAssignedDisasterId() == 0)) {
                                            badgeClass = "success";
                                        } else if (team.getAssignedDisasterId() != null && team.getAssignedDisasterId() > 0) {
                                            badgeClass = "warning";
                                        }
                                        %>
                                        <span class="badge badge-<%= badgeClass %>">
                                            <%= team.getStatus() %><% if (team.getAssignedDisasterId() != null && team.getAssignedDisasterId() > 0) { %> (Assigned)<% } %>
                                        </span>
                                    </td>
                                    <td><%= team.getContact() %></td>
                                </tr>
                        <%  }
                        } else { %>
                            <tr><td colspan="6" style="text-align: center;">No teams available</td></tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Report Disaster Modal -->
    <div id="reportDisasterModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h2>Report New Disaster</h2>
                <span class="close" onclick="closeModal('reportDisasterModal')">&times;</span>
            </div>
            <div class="modal-body">
                <form id="reportDisasterForm">
                    <div class="form-group">
                        <label>Disaster Type *</label>
                        <select id="disasterType" required>
                            <option value="">Select Type</option>
                            <option value="Flood">Flood</option>
                            <option value="Earthquake">Earthquake</option>
                            <option value="Fire">Fire</option>
                            <option value="Cyclone">Cyclone</option>
                            <option value="Landslide">Landslide</option>
                            <option value="Tsunami">Tsunami</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Severity *</label>
                        <select id="disasterSeverity" required>
                            <option value="">Select Severity</option>
                            <option value="Low">Low</option>
                            <option value="Medium">Medium</option>
                            <option value="High">High</option>
                            <option value="Critical">Critical</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Location *</label>
                        <input type="text" id="disasterLocation" placeholder="Enter location" required>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Latitude *</label>
                            <input type="number" step="any" id="disasterLatitude" required>
                        </div>
                        <div class="form-group">
                            <label>Longitude *</label>
                            <input type="number" step="any" id="disasterLongitude" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <button type="button" class="btn btn-secondary" onclick="toggleMapPicker()" style="width: 100%;">
                            <i class="fas fa-map-marked-alt"></i> Pick Location on Map
                        </button>
                    </div>
                    <div id="mapPicker" style="height: 300px; border-radius: 0.5rem; border: 1px solid var(--border); margin-bottom: 1rem; display: none;"></div>
                    <div class="form-group">
                        <label>Description *</label>
                        <textarea id="disasterDescription" rows="3" required></textarea>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Affected People</label>
                            <input type="number" id="affectedPeople" value="0">
                        </div>
                        <div class="form-group">
                            <label>Alert Radius (km)</label>
                            <input type="number" id="alertRadius" value="5">
                        </div>
                    </div>
                    <div class="modal-buttons">
                        <button type="button" class="btn btn-secondary" onclick="closeModal('reportDisasterModal')">Cancel</button>
                        <button type="submit" class="btn btn-primary">Report Disaster</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Assign Team Modal -->
    <div id="assignTeamModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h2>Assign Rescue Team</h2>
                <span class="close" onclick="closeModal('assignTeamModal')">&times;</span>
            </div>
            <div class="modal-body">
                <form id="assignTeamForm">
                    <input type="hidden" id="assignDisasterId">
                    <div class="form-group">
                        <label>Select Team *</label>
                        <select id="assignTeamId" required>
                            <option value="">Select a team</option>
                            <% if (teams != null) {
                                for (RescueTeam team : teams) {
                                    String status = team.getStatus() != null ? team.getStatus().toUpperCase() : "";
                                    if ("IDLE".equals(status) && (team.getAssignedDisasterId() == null || team.getAssignedDisasterId() == 0)) { %>
                                        <option value="<%= team.getId() %>">
                                            <%= team.getId() %> - <%= team.getName() %> (<%= team.getMembers() %> members) - <%= team.getStatus() %>
                                        </option>
                            <%      }
                                }
                            } %>
                        </select>
                    </div>
                    <div class="modal-buttons">
                        <button type="button" class="btn btn-secondary" onclick="closeModal('assignTeamModal')">Cancel</button>
                        <button type="submit" class="btn btn-primary">Assign Team</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://maps.googleapis.com/maps/api/js?key=AIzaSyBWak1GmJvHzfiRHKnE9_oHAzsuZtwEqrU"></script>
    <script>
        let map;
        const disasters = <%= new com.google.gson.Gson().toJson(disasters) %>;
        const contextPath = '<%= request.getContextPath() %>';

        // Initialize map
        function initMap() {
            map = new google.maps.Map(document.getElementById('map'), {
                center: { lat: 30.7333, lng: 76.7794 },
                zoom: 8,
                styles: [
                    {
                        featureType: 'poi',
                        elementType: 'labels',
                        stylers: [{ visibility: 'off' }]
                    }
                ]
            });

            // Add markers for disasters
            disasters.forEach(disaster => {
                const marker = new google.maps.Marker({
                    position: { lat: disaster.latitude, lng: disaster.longitude },
                    map: map,
                    title: disaster.type + ' - ' + disaster.location,
                    icon: {
                        url: 'http://maps.google.com/mapfiles/ms/icons/' + getSeverityColor(disaster.severity) + '-dot.png'
                    }
                });

                const infowindow = new google.maps.InfoWindow({
                    content: '<div><strong>' + disaster.type + '</strong><br>' +
                             'Location: ' + disaster.location + '<br>' +
                             'Severity: ' + disaster.severity + '<br>' +
                             'Status: ' + disaster.status + '</div>'
                });

                marker.addListener('click', function() {
                    infowindow.open(map, marker);
                });
            });
        }

        function getSeverityColor(severity) {
            switch(severity) {
                case 'Critical': return 'red';
                case 'High': return 'orange';
                case 'Medium': return 'yellow';
                case 'Low': return 'green';
                default: return 'blue';
            }
        }

        // Initialize map on load
        window.onload = function() {
            initMap();
            captureGeolocation();
        };

        let currentLat, currentLng;
        let mapPickerMap, mapPickerMarker;

        function captureGeolocation() {
            if (navigator.geolocation) {
                navigator.geolocation.getCurrentPosition(
                    function(position) {
                        currentLat = position.coords.latitude;
                        currentLng = position.coords.longitude;
                        
                        document.getElementById('disasterLatitude').value = currentLat.toFixed(7);
                        document.getElementById('disasterLongitude').value = currentLng.toFixed(7);
                        
                        console.log('Location captured:', currentLat, currentLng);
                    },
                    function(error) {
                        console.error('Geolocation error:', error);
                        // Set default coordinates if geolocation fails
                        document.getElementById('disasterLatitude').value = '30.7333';
                        document.getElementById('disasterLongitude').value = '76.7794';
                        console.log('Using default coordinates');
                    },
                    {
                        enableHighAccuracy: true,
                        timeout: 10000,
                        maximumAge: 0
                    }
                );
            } else {
                // Set default coordinates if geolocation not supported
                document.getElementById('disasterLatitude').value = '30.7333';
                document.getElementById('disasterLongitude').value = '76.7794';
            }
        }

        function toggleMapPicker() {
            const mapPickerDiv = document.getElementById('mapPicker');
            if (mapPickerDiv.style.display === 'none') {
                mapPickerDiv.style.display = 'block';
                initMapPicker();
            } else {
                mapPickerDiv.style.display = 'none';
            }
        }

        function initMapPicker() {
            const latInput = document.getElementById('disasterLatitude');
            const lngInput = document.getElementById('disasterLongitude');
            
            const lat = parseFloat(latInput.value) || currentLat || 30.7333;
            const lng = parseFloat(lngInput.value) || currentLng || 76.7794;

            mapPickerMap = new google.maps.Map(document.getElementById('mapPicker'), {
                center: { lat: lat, lng: lng },
                zoom: 12
            });

            mapPickerMarker = new google.maps.Marker({
                position: { lat: lat, lng: lng },
                map: mapPickerMap,
                draggable: true,
                title: 'Drag to select location'
            });

            // Update coordinates when marker is dragged
            mapPickerMarker.addListener('dragend', function() {
                const position = mapPickerMarker.getPosition();
                latInput.value = position.lat().toFixed(7);
                lngInput.value = position.lng().toFixed(7);
            });

            // Update coordinates and marker when map is clicked
            mapPickerMap.addListener('click', function(e) {
                const position = e.latLng;
                mapPickerMarker.setPosition(position);
                latInput.value = position.lat().toFixed(7);
                lngInput.value = position.lng().toFixed(7);
            });
        }

        function showReportDisasterModal() {
            document.getElementById('reportDisasterModal').style.display = 'block';
            document.getElementById('mapPicker').style.display = 'none';
            // Clear previous values
            document.getElementById('disasterLatitude').value = '';
            document.getElementById('disasterLongitude').value = '';
            captureGeolocation();
        }

        function showAssignTeamModal(disasterId) {
            document.getElementById('assignDisasterId').value = disasterId;
            document.getElementById('assignTeamModal').style.display = 'block';
        }

        function closeModal(modalId) {
            document.getElementById(modalId).style.display = 'none';
        }

        // Report Disaster
        document.getElementById('reportDisasterForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new URLSearchParams();
            formData.append('action', 'create');
            formData.append('type', document.getElementById('disasterType').value);
            formData.append('severity', document.getElementById('disasterSeverity').value);
            formData.append('location', document.getElementById('disasterLocation').value);
            formData.append('latitude', document.getElementById('disasterLatitude').value);
            formData.append('longitude', document.getElementById('disasterLongitude').value);
            formData.append('description', document.getElementById('disasterDescription').value);
            formData.append('affectedPeople', document.getElementById('affectedPeople').value);
            formData.append('alertRadius', document.getElementById('alertRadius').value);

            fetch(contextPath + '/api/disasters', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Disaster reported successfully! SMS alerts sent to ' + data.smsSent + ' users.');
                    closeModal('reportDisasterModal');
                    location.reload();
                } else {
                    alert('Error: ' + (data.error || data.message));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to report disaster');
            });
        });

        // Assign Team
        document.getElementById('assignTeamForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new URLSearchParams();
            formData.append('action', 'assignTeam');
            formData.append('disasterId', document.getElementById('assignDisasterId').value);
            formData.append('teamId', document.getElementById('assignTeamId').value);

            fetch(contextPath + '/api/disasters', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Team assigned successfully!');
                    closeModal('assignTeamModal');
                    location.reload();
                } else {
                    alert('Error: ' + (data.error || data.message));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to assign team');
            });
        });

        // Resolve Help Request
        function resolveRequest(requestId) {
            if (!confirm('Mark this request as resolved?')) return;

            const formData = new URLSearchParams();
            formData.append('action', 'resolve');
            formData.append('requestId', requestId);

            fetch(contextPath + '/api/help-requests', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Request resolved successfully!');
                    location.reload();
                } else {
                    alert('Error: ' + (data.error || data.message));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to resolve request');
            });
        }

        // Close modal when clicking outside
        window.onclick = function(event) {
            if (event.target.classList.contains('modal')) {
                event.target.style.display = 'none';
            }
        }
    </script>
</body>
</html>
