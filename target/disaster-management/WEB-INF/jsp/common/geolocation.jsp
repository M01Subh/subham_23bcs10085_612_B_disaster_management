<%-- 
    Geolocation Utility Component
    Automatically captures and updates user's GPS coordinates
    Include this in all pages that need location tracking
--%>

<script>
// Global geolocation variables
let userLatitude = null;
let userLongitude = null;
let userLocation = null;
let locationAccuracy = null;
let locationWatchId = null;

/**
 * Get user's current geolocation
 */
function getCurrentLocation(successCallback, errorCallback) {
    if (!navigator.geolocation) {
        console.error('Geolocation is not supported by this browser.');
        if (errorCallback) errorCallback(new Error('Geolocation not supported'));
        return;
    }

    console.log('Requesting geolocation...');
    
    navigator.geolocation.getCurrentPosition(
        function(position) {
            userLatitude = position.coords.latitude;
            userLongitude = position.coords.longitude;
            locationAccuracy = position.coords.accuracy;
            
            console.log('Location obtained:', {
                lat: userLatitude,
                lng: userLongitude,
                accuracy: locationAccuracy + 'm'
            });
            
            // Reverse geocode to get address
            reverseGeocode(userLatitude, userLongitude, function(address) {
                userLocation = address;
                console.log('Address:', userLocation);
                
                // Update server with new location
                updateServerLocation();
                
                if (successCallback) {
                    successCallback({
                        latitude: userLatitude,
                        longitude: userLongitude,
                        location: userLocation,
                        accuracy: locationAccuracy
                    });
                }
            });
        },
        function(error) {
            console.error('Geolocation error:', error.message);
            
            let errorMsg = 'Unable to get location. ';
            switch(error.code) {
                case error.PERMISSION_DENIED:
                    errorMsg += 'Permission denied. Please enable location access.';
                    break;
                case error.POSITION_UNAVAILABLE:
                    errorMsg += 'Location information unavailable.';
                    break;
                case error.TIMEOUT:
                    errorMsg += 'Location request timed out.';
                    break;
                default:
                    errorMsg += 'Unknown error occurred.';
            }
            
            if (errorCallback) errorCallback(new Error(errorMsg));
        },
        {
            enableHighAccuracy: true,
            timeout: 10000,
            maximumAge: 0
        }
    );
}

/**
 * Start watching user's location (continuous tracking)
 */
function startLocationTracking() {
    if (!navigator.geolocation) return;
    
    if (locationWatchId) {
        navigator.geolocation.clearWatch(locationWatchId);
    }
    
    locationWatchId = navigator.geolocation.watchPosition(
        function(position) {
            userLatitude = position.coords.latitude;
            userLongitude = position.coords.longitude;
            locationAccuracy = position.coords.accuracy;
            
            console.log('Location updated:', {
                lat: userLatitude,
                lng: userLongitude,
                accuracy: locationAccuracy + 'm'
            });
            
            // Update server every 2 minutes if location changed significantly
            updateServerLocation();
        },
        function(error) {
            console.error('Location tracking error:', error.message);
        },
        {
            enableHighAccuracy: true,
            timeout: 30000,
            maximumAge: 60000 // Cache for 1 minute
        }
    );
    
    console.log('Location tracking started');
}

/**
 * Stop watching user's location
 */
function stopLocationTracking() {
    if (locationWatchId) {
        navigator.geolocation.clearWatch(locationWatchId);
        locationWatchId = null;
        console.log('Location tracking stopped');
    }
}

/**
 * Update server with current location
 */
function updateServerLocation() {
    if (!userLatitude || !userLongitude) return;
    
    fetch('${pageContext.request.contextPath}/api/location/update', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            latitude: userLatitude,
            longitude: userLongitude,
            location: userLocation || 'Unknown',
            accuracy: locationAccuracy
        })
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            console.log('Server location updated successfully');
        }
    })
    .catch(error => {
        console.error('Failed to update server location:', error);
    });
}

/**
 * Reverse geocode coordinates to address using Google Maps API
 */
function reverseGeocode(lat, lng, callback) {
    const geocoder = new google.maps.Geocoder();
    const latlng = { lat: parseFloat(lat), lng: parseFloat(lng) };
    
    geocoder.geocode({ location: latlng }, function(results, status) {
        if (status === 'OK' && results[0]) {
            const address = results[0].formatted_address;
            if (callback) callback(address);
        } else {
            console.error('Geocoder failed:', status);
            if (callback) callback('Unknown Location');
        }
    });
}

/**
 * Automatically fill form fields with current location
 */
function fillLocationFields(latFieldId, lngFieldId, locationFieldId) {
    getCurrentLocation(function(coords) {
        if (latFieldId && document.getElementById(latFieldId)) {
            document.getElementById(latFieldId).value = coords.latitude;
        }
        if (lngFieldId && document.getElementById(lngFieldId)) {
            document.getElementById(lngFieldId).value = coords.longitude;
        }
        if (locationFieldId && document.getElementById(locationFieldId)) {
            document.getElementById(locationFieldId).value = coords.location;
        }
        
        // Show success message
        showLocationStatus('Location detected: ' + coords.location, 'success');
    }, function(error) {
        showLocationStatus(error.message, 'error');
    });
}

/**
 * Show location status message
 */
function showLocationStatus(message, type) {
    const statusDiv = document.getElementById('location-status');
    if (statusDiv) {
        statusDiv.textContent = message;
        statusDiv.className = 'location-status ' + (type === 'success' ? 'success' : 'error');
        statusDiv.style.display = 'block';
        
        setTimeout(function() {
            statusDiv.style.display = 'none';
        }, 5000);
    }
}

/**
 * Get distance between two points (Haversine formula)
 */
function calculateDistance(lat1, lon1, lat2, lon2) {
    const R = 6371; // Radius of Earth in kilometers
    const dLat = (lat2 - lat1) * Math.PI / 180;
    const dLon = (lon2 - lon1) * Math.PI / 180;
    const a = Math.sin(dLat/2) * Math.sin(dLat/2) +
              Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
              Math.sin(dLon/2) * Math.sin(dLon/2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
    return R * c; // Distance in kilometers
}

/**
 * Request location permission with user-friendly prompt
 */
function requestLocationPermission() {
    if (!navigator.geolocation) {
        alert('Geolocation is not supported by your browser. Please use a modern browser.');
        return;
    }
    
    const message = 'This application needs your location to:\n' +
                   '• Send SMS alerts for nearby disasters\n' +
                   '• Help rescue teams find you quickly\n' +
                   '• Provide accurate emergency response\n\n' +
                   'Click OK to enable location access.';
    
    if (confirm(message)) {
        getCurrentLocation(
            function(coords) {
                alert('Location access granted! You are at:\n' + coords.location);
            },
            function(error) {
                alert('Location access denied or unavailable.\n' + error.message + '\n\n' +
                      'Please enable location in your browser settings.');
            }
        );
    }
}

// Initialize geolocation on page load
document.addEventListener('DOMContentLoaded', function() {
    console.log('Geolocation utility loaded');
    
    // Automatically get location on page load
    getCurrentLocation(
        function(coords) {
            console.log('Initial location captured successfully');
            
            // Start continuous tracking (updates every 2 minutes)
            startLocationTracking();
        },
        function(error) {
            console.warn('Initial location capture failed:', error.message);
            
            // Show permission request after 3 seconds
            setTimeout(function() {
                const permissionDiv = document.createElement('div');
                permissionDiv.innerHTML = `
                    <div style="position: fixed; top: 20px; left: 50%; transform: translateX(-50%); 
                                background: #ff9800; color: white; padding: 15px 25px; 
                                border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.2); 
                                z-index: 10000; max-width: 500px;">
                        <strong>📍 Location Required</strong><br>
                        Please enable location access for emergency alerts and accurate response.
                        <button onclick="requestLocationPermission(); this.parentElement.remove();" 
                                style="margin-left: 10px; padding: 5px 15px; background: white; 
                                       color: #ff9800; border: none; border-radius: 4px; 
                                       cursor: pointer; font-weight: bold;">
                            Enable
                        </button>
                        <button onclick="this.parentElement.remove();" 
                                style="margin-left: 5px; padding: 5px 15px; background: transparent; 
                                       color: white; border: 1px solid white; border-radius: 4px; 
                                       cursor: pointer;">
                            Later
                        </button>
                    </div>
                `;
                document.body.appendChild(permissionDiv);
            }, 3000);
        }
    );
    
    // Update server location every 5 minutes
    setInterval(function() {
        if (userLatitude && userLongitude) {
            updateServerLocation();
        }
    }, 300000); // 5 minutes
});

// Cleanup on page unload
window.addEventListener('beforeunload', function() {
    stopLocationTracking();
});
</script>

<!-- Location status display -->
<div id="location-status" style="display: none; position: fixed; bottom: 20px; right: 20px; 
     padding: 12px 20px; border-radius: 6px; z-index: 9999; font-size: 14px; 
     box-shadow: 0 2px 8px rgba(0,0,0,0.15);"></div>

<style>
.location-status {
    animation: slideIn 0.3s ease-out;
}

.location-status.success {
    background-color: #4caf50;
    color: white;
}

.location-status.error {
    background-color: #f44336;
    color: white;
}

@keyframes slideIn {
    from {
        transform: translateX(400px);
        opacity: 0;
    }
    to {
        transform: translateX(0);
        opacity: 1;
    }
}
</style>
