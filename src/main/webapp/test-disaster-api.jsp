<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Test Disaster API</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 50px auto;
            padding: 20px;
            background: #f5f5f5;
        }
        .container {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        h1 {
            color: #333;
        }
        button {
            background: #ff6b6b;
            color: white;
            border: none;
            padding: 15px 30px;
            font-size: 16px;
            border-radius: 5px;
            cursor: pointer;
            margin: 10px 5px;
        }
        button:hover {
            background: #ee5a52;
        }
        #result {
            margin-top: 20px;
            padding: 15px;
            background: #f9f9f9;
            border-left: 4px solid #4CAF50;
            display: none;
        }
        .error {
            border-left-color: #f44336;
        }
        .success {
            border-left-color: #4CAF50;
        }
        pre {
            background: #272822;
            color: #f8f8f2;
            padding: 15px;
            border-radius: 5px;
            overflow-x: auto;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🧪 Test Disaster API</h1>
        <p>Click the button below to test the disaster reporting API endpoint.</p>
        
        <button onclick="testDisasterAPI()">📝 Test Report Disaster</button>
        <button onclick="testMapLoad()">🗺️ Test Google Maps</button>
        <button onclick="testGeolocation()">📍 Test Geolocation</button>
        
        <div id="result"></div>
    </div>

    <script>
        function showResult(message, isError = false, data = null) {
            const resultDiv = document.getElementById('result');
            resultDiv.style.display = 'block';
            resultDiv.className = isError ? 'error' : 'success';
            
            let html = '<strong>' + message + '</strong>';
            if (data) {
                html += '<pre>' + JSON.stringify(data, null, 2) + '</pre>';
            }
            resultDiv.innerHTML = html;
        }

        function testDisasterAPI() {
            showResult('⏳ Testing disaster API...', false);
            
            const testData = {
                type: 'Fire',
                severity: 'High',
                location: 'Test Location - Chandigarh',
                latitude: 30.7333,
                longitude: 76.7794,
                description: 'Test disaster report from API test page',
                affectedPeople: 10,
                alertRadiusKm: 5
            };
            
            console.log('Sending test disaster:', testData);
            
            fetch('<%= request.getContextPath() %>/api/disaster', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'Accept': 'application/json'
                },
                body: JSON.stringify(testData)
            })
            .then(response => {
                console.log('Response status:', response.status);
                console.log('Response headers:', response.headers);
                
                if (response.status === 201 || response.status === 200) {
                    return response.json();
                } else {
                    return response.text().then(text => {
                        console.error('Error response:', text);
                        throw new Error('Server returned status ' + response.status + ': ' + text);
                    });
                }
            })
            .then(result => {
                console.log('Success response:', result);
                showResult('✅ Disaster created successfully!', false, result);
            })
            .catch(error => {
                console.error('Error:', error);
                showResult('❌ Error: ' + error.message, true);
            });
        }
        
        function testMapLoad() {
            showResult('⏳ Testing Google Maps API...', false);
            
            if (typeof google !== 'undefined' && google.maps) {
                showResult('✅ Google Maps API loaded successfully!', false, {
                    version: google.maps.version || 'Unknown',
                    status: 'Ready'
                });
            } else {
                showResult('❌ Google Maps API not loaded', true, {
                    error: 'google.maps is undefined',
                    suggestion: 'Check API key and network connection'
                });
            }
        }
        
        function testGeolocation() {
            showResult('⏳ Testing browser geolocation...', false);
            
            if (!navigator.geolocation) {
                showResult('❌ Geolocation not supported', true);
                return;
            }
            
            navigator.geolocation.getCurrentPosition(
                position => {
                    showResult('✅ Geolocation working!', false, {
                        latitude: position.coords.latitude,
                        longitude: position.coords.longitude,
                        accuracy: position.coords.accuracy + ' meters'
                    });
                },
                error => {
                    showResult('❌ Geolocation error: ' + error.message, true, {
                        code: error.code,
                        message: error.message
                    });
                },
                {
                    enableHighAccuracy: true,
                    timeout: 5000
                }
            );
        }
    </script>
</body>
</html>
