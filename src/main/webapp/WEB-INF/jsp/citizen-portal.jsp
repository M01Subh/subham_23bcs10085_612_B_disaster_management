<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.disaster.model.*" %>
<%
    String userName = (String) session.getAttribute("userName");
    String userPhone = (String) session.getAttribute("userPhone");
    Integer userId = (Integer) session.getAttribute("userId");
    List<Disaster> disasters = (List<Disaster>) request.getAttribute("disasters");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Citizen Portal - Disaster Management</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        <%@ include file="/WEB-INF/jsp/common/header.jsp" %>
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <div class="header-left">
            <h1><i class="fas fa-home" style="color: #3b82f6;"></i> Citizen Portal</h1>
            <p>Emergency Help & Disaster Information</p>
        </div>
        <div class="header-right">
            <span class="user-name"><i class="fas fa-user"></i> <%= userName %></span>
            <a href="<%= request.getContextPath() %>/logout" class="btn btn-logout"><i class="fas fa-sign-out-alt"></i> Logout</a>
        </div>
    </div>

    <div class="container">
        <!-- Emergency Actions -->
        <div class="stats-grid">
            <div class="stat-card" style="cursor: pointer;" onclick="showReportDisasterModal()">
                <div class="stat-icon" style="background: #ef4444;">
                    <i class="fas fa-exclamation-triangle"></i>
                </div>
                <div class="stat-info">
                    <h3>Report</h3>
                    <p>Report a Disaster</p>
                </div>
            </div>
            <div class="stat-card" style="cursor: pointer;" onclick="showHelpRequestModal()">
                <div class="stat-icon" style="background: #f59e0b;">
                    <i class="fas fa-hand-holding-heart"></i>
                </div>
                <div class="stat-info">
                    <h3>Request</h3>
                    <p>Request Help</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background: #3b82f6;">
                    <i class="fas fa-bell"></i>
                </div>
                <div class="stat-info">
                    <h3><%= disasters != null ? disasters.size() : 0 %></h3>
                    <p>Active Alerts</p>
                </div>
            </div>
        </div>

        <!-- Active Disasters Map -->
        <div class="section">
            <h2><i class="fas fa-map-marked-alt"></i> Disaster Map</h2>
            <div id="map" style="height: 450px; border-radius: 0.5rem; position: relative; border: 1px solid var(--border);">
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
        </div>

        <!-- Active Disasters List -->
        <div class="section">
            <h2><i class="fas fa-exclamation-triangle"></i> Active Disasters Near You</h2>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Type</th>
                            <th>Location</th>
                            <th>Severity</th>
                            <th>Status</th>
                            <th>Description</th>
                            <th>Reported</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (disasters != null && !disasters.isEmpty()) {
                            for (Disaster d : disasters) { %>
                                <tr>
                                    <td><span class="badge badge-warning"><%= d.getType() %></span></td>
                                    <td><%= d.getLocation() %></td>
                                    <td><span class="badge badge-<%= d.getSeverity().toLowerCase() %>"><%= d.getSeverity() %></span></td>
                                    <td><%= d.getStatus() %></td>
                                    <td><%= d.getDescription() %></td>
                                    <td><%= new java.text.SimpleDateFormat("dd MMM yyyy HH:mm").format(d.getReportedAt()) %></td>
                                </tr>
                        <%  }
                        } else { %>
                            <tr><td colspan="6" style="text-align: center;">No active disasters in your area</td></tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Safety Tips -->
        <div class="section">
            <h2><i class="fas fa-shield-alt"></i> Safety Tips</h2>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px;">
                <div style="padding: 15px; background: #f8f9fa; border-radius: 8px;">
                    <h3 style="color: #667eea; margin-bottom: 10px;"><i class="fas fa-water"></i> Flood Safety</h3>
                    <ul style="margin-left: 20px; line-height: 1.8;">
                        <li>Move to higher ground immediately</li>
                        <li>Avoid walking through flood water</li>
                        <li>Stay away from electrical lines</li>
                    </ul>
                </div>
                <div style="padding: 15px; background: #f8f9fa; border-radius: 8px;">
                    <h3 style="color: #667eea; margin-bottom: 10px;"><i class="fas fa-house-damage"></i> Earthquake Safety</h3>
                    <ul style="margin-left: 20px; line-height: 1.8;">
                        <li>Drop, Cover, and Hold On</li>
                        <li>Stay away from windows and heavy furniture</li>
                        <li>Exit building after tremors stop</li>
                    </ul>
                </div>
                <div style="padding: 15px; background: #f8f9fa; border-radius: 8px;">
                    <h3 style="color: #667eea; margin-bottom: 10px;"><i class="fas fa-fire"></i> Fire Safety</h3>
                    <ul style="margin-left: 20px; line-height: 1.8;">
                        <li>Evacuate immediately</li>
                        <li>Stay low to avoid smoke</li>
                        <li>Call emergency services</li>
                    </ul>
                </div>
            </div>
        </div>
    </div>

    <!-- Report Disaster Modal -->
    <div id="reportDisasterModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h2>Report a Disaster</h2>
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
                        <input type="text" id="disasterLocation" placeholder="Location will be auto-captured" required>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Latitude * (Auto-detected)</label>
                            <input type="number" step="any" id="disasterLatitude" readonly required style="background-color: #f3f4f6; cursor: not-allowed;">
                        </div>
                        <div class="form-group">
                            <label>Longitude * (Auto-detected)</label>
                            <input type="number" step="any" id="disasterLongitude" readonly required style="background-color: #f3f4f6; cursor: not-allowed;">
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Description *</label>
                        <textarea id="disasterDescription" rows="3" placeholder="Describe what you're seeing..." required></textarea>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Estimated Affected People</label>
                            <input type="number" id="affectedPeople" value="0">
                        </div>
                        <div class="form-group">
                            <label>Alert Radius (km)</label>
                            <input type="number" id="alertRadius" value="5">
                        </div>
                    </div>
                    <div class="modal-buttons">
                        <button type="button" class="btn btn-secondary" onclick="closeModal('reportDisasterModal')">Cancel</button>
                        <button type="submit" class="btn btn-danger">Report Disaster</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Help Request Modal -->
    <div id="helpRequestModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h2>Request Emergency Help</h2>
                <span class="close" onclick="closeModal('helpRequestModal')">&times;</span>
            </div>
            <div class="modal-body">
                <form id="helpRequestForm">
                    <div class="form-group">
                        <label>Your Name *</label>
                        <input type="text" id="citizenName" value="<%= userName %>" required>
                    </div>
                    <div class="form-group">
                        <label>Contact Phone *</label>
                        <input type="text" id="citizenPhone" value="<%= userPhone %>" required>
                    </div>
                    <div class="form-group">
                        <label>Location *</label>
                        <input type="text" id="helpLocation" placeholder="Location will be auto-captured" required>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Latitude * (Auto-detected)</label>
                            <input type="number" step="any" id="helpLatitude" readonly required style="background-color: #f3f4f6; cursor: not-allowed;">
                        </div>
                        <div class="form-group">
                            <label>Longitude * (Auto-detected)</label>
                            <input type="number" step="any" id="helpLongitude" readonly required style="background-color: #f3f4f6; cursor: not-allowed;">
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Describe Your Emergency *</label>
                        <textarea id="helpDescription" rows="4" placeholder="Tell us what help you need..." required></textarea>
                    </div>
                    <div class="modal-buttons">
                        <button type="button" class="btn btn-secondary" onclick="closeModal('helpRequestModal')">Cancel</button>
                        <button type="submit" class="btn btn-danger">Request Help</button>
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
        let currentLat, currentLng;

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
                    content: '<div style="padding: 10px;"><strong>' + disaster.type + '</strong><br>' +
                             'Location: ' + disaster.location + '<br>' +
                             'Severity: <span style="color: red;">' + disaster.severity + '</span><br>' +
                             'Status: ' + disaster.status + '<br>' +
                             'Description: ' + disaster.description + '</div>'
                });

                marker.addListener('click', function() {
                    infowindow.open(map, marker);
                });
            });

            // Add user location marker if available
            if (navigator.geolocation) {
                navigator.geolocation.getCurrentPosition(function(position) {
                    const userLocation = {
                        lat: position.coords.latitude,
                        lng: position.coords.longitude
                    };

                    new google.maps.Marker({
                        position: userLocation,
                        map: map,
                        title: 'Your Location',
                        icon: {
                            url: 'http://maps.google.com/mapfiles/ms/icons/blue-dot.png'
                        }
                    });

                    map.setCenter(userLocation);
                });
            }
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
        };

        function captureGeolocation(callback) {
            if (navigator.geolocation) {
                navigator.geolocation.getCurrentPosition(
                    function(position) {
                        currentLat = position.coords.latitude;
                        currentLng = position.coords.longitude;
                        console.log('Accurate location captured:', currentLat, currentLng, 'Accuracy:', position.coords.accuracy, 'meters');
                        if (callback) callback(currentLat, currentLng);
                    }, 
                    function(error) {
                        console.error('Geolocation error:', error);
                        alert('Unable to get your location. Error: ' + error.message + '. Please enable location services and try again.');
                    },
                    {
                        enableHighAccuracy: true,
                        timeout: 10000,
                        maximumAge: 0
                    }
                );
            } else {
                alert('Geolocation is not supported by your browser.');
            }
        }

        function showReportDisasterModal() {
            document.getElementById('reportDisasterModal').style.display = 'block';
            // Clear previous values
            document.getElementById('disasterLatitude').value = '';
            document.getElementById('disasterLongitude').value = '';
            document.getElementById('disasterLocation').value = '';
            
            captureGeolocation(function(lat, lng) {
                document.getElementById('disasterLatitude').value = lat.toFixed(7);
                document.getElementById('disasterLongitude').value = lng.toFixed(7);
                document.getElementById('disasterLocation').value = 'Lat: ' + lat.toFixed(4) + ', Lng: ' + lng.toFixed(4);
            });
        }

        function showHelpRequestModal() {
            document.getElementById('helpRequestModal').style.display = 'block';
            // Clear previous values
            document.getElementById('helpLatitude').value = '';
            document.getElementById('helpLongitude').value = '';
            document.getElementById('helpLocation').value = '';
            
            captureGeolocation(function(lat, lng) {
                document.getElementById('helpLatitude').value = lat.toFixed(7);
                document.getElementById('helpLongitude').value = lng.toFixed(7);
                document.getElementById('helpLocation').value = 'Lat: ' + lat.toFixed(4) + ', Lng: ' + lng.toFixed(4);
            });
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
                    alert('Disaster reported successfully! Emergency teams have been notified.\nSMS alerts sent to ' + data.smsSent + ' nearby users.');
                    closeModal('reportDisasterModal');
                    location.reload();
                } else {
                    alert('Error: ' + (data.error || data.message));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to report disaster. Please try again.');
            });
        });

        // Help Request
        document.getElementById('helpRequestForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new URLSearchParams();
            formData.append('action', 'create');
            formData.append('citizenName', document.getElementById('citizenName').value);
            formData.append('phone', document.getElementById('citizenPhone').value);
            formData.append('location', document.getElementById('helpLocation').value);
            formData.append('latitude', document.getElementById('helpLatitude').value);
            formData.append('longitude', document.getElementById('helpLongitude').value);
            formData.append('description', document.getElementById('helpDescription').value);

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
                    alert('Help request submitted successfully! Emergency teams have been notified and will assist you shortly.');
                    closeModal('helpRequestModal');
                    // Reset form
                    document.getElementById('helpRequestForm').reset();
                } else {
                    alert('Error: ' + (data.error || data.message));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to submit help request. Please try again.');
            });
        });

        // Close modal when clicking outside
        window.onclick = function(event) {
            if (event.target.classList.contains('modal')) {
                event.target.style.display = 'none';
            }
        }
    </script>
</body>
</html>
