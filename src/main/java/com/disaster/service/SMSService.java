package com.disaster.service;

import com.disaster.model.Disaster;
import com.disaster.model.User;

import java.util.List;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Mock SMS Service - Simulates SMS sending without external dependencies
 * In production, integrate with actual SMS provider (Twilio, AWS SNS, etc.)
 */
public class SMSService {
    
    private static final DateTimeFormatter TIME_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
    
    /**
     * Sends disaster alert to a user (Mock implementation)
     */
    public static boolean sendDisasterAlert(User user, Disaster disaster) {
        try {
            String messageBody = String.format(
                "🚨 DISASTER ALERT!\n\n" +
                "Type: %s\n" +
                "Location: %s\n" +
                "Severity: %s\n" +
                "Status: %s\n\n" +
                "Description: %s\n\n" +
                "Stay safe! Follow emergency protocols.",
                disaster.getType(),
                disaster.getLocation(),
                disaster.getSeverity(),
                disaster.getStatus(),
                disaster.getDescription()
            );
            
            logSMS(user.getPhone(), messageBody, "DISASTER_ALERT");
            return true;
        } catch (Exception e) {
            System.err.println("Failed to send SMS to " + user.getPhone() + ": " + e.getMessage());
            return false;
        }
    }
    
    /**
     * Sends bulk disaster alerts to multiple users
     */
    public static int sendBulkDisasterAlerts(List<User> users, Disaster disaster) {
        int successCount = 0;
        System.out.println("\n========== BULK SMS ALERT ==========");
        System.out.println("Sending disaster alerts to " + users.size() + " users...\n");
        
        for (User user : users) {
            if (sendDisasterAlert(user, disaster)) {
                successCount++;
            }
        }
        
        System.out.println("\n✓ Successfully sent " + successCount + "/" + users.size() + " alerts");
        System.out.println("====================================\n");
        return successCount;
    }
    
    /**
     * Sends help request notification (Mock implementation)
     */
    public static boolean sendHelpRequestNotification(String phone, String message) {
        try {
            logSMS(phone, message, "HELP_REQUEST");
            return true;
        } catch (Exception e) {
            System.err.println("Failed to send SMS to " + phone + ": " + e.getMessage());
            return false;
        }
    }
    
    /**
     * Sends rescue team assignment notification
     */
    public static boolean sendRescueTeamNotification(String phone, String message) {
        try {
            logSMS(phone, message, "RESCUE_ASSIGNMENT");
            return true;
        } catch (Exception e) {
            System.err.println("Failed to send SMS to " + phone + ": " + e.getMessage());
            return false;
        }
    }
    
    /**
     * Logs SMS to console (simulates actual sending)
     */
    private static void logSMS(String toPhone, String message, String type) {
        String timestamp = LocalDateTime.now().format(TIME_FORMATTER);
        
        System.out.println("╔══════════════════════════════════════════════════════════╗");
        System.out.println("║                    SMS SENT (MOCK)                       ║");
        System.out.println("╠══════════════════════════════════════════════════════════╣");
        System.out.println("  Type:      " + type);
        System.out.println("  To:        " + toPhone);
        System.out.println("  Timestamp: " + timestamp);
        System.out.println("  ─────────────────────────────────────────────────────────");
        System.out.println("  Message:");
        System.out.println("  " + message.replace("\n", "\n  "));
        System.out.println("╚══════════════════════════════════════════════════════════╝");
        System.out.println();
    }
    
    /**
     * Validates phone number format
     */
    public static boolean isValidPhoneNumber(String phone) {
        if (phone == null || phone.trim().isEmpty()) {
            return false;
        }
        // Basic validation - adjust based on your region
        String cleaned = phone.replaceAll("[^0-9+]", "");
        return cleaned.length() >= 10 && cleaned.length() <= 15;
    }
    
    /**
     * Formats phone number for display
     */
    public static String formatPhoneNumber(String phone) {
        if (phone == null) return "";
        String cleaned = phone.replaceAll("[^0-9+]", "");
        
        // Format as +XX-XXXXXXXXXX if starts with +
        if (cleaned.startsWith("+") && cleaned.length() > 3) {
            return cleaned.substring(0, 3) + "-" + cleaned.substring(3);
        }
        
        // Format as XXX-XXX-XXXX for 10 digit numbers
        if (cleaned.length() == 10) {
            return cleaned.substring(0, 3) + "-" + 
                   cleaned.substring(3, 6) + "-" + 
                   cleaned.substring(6);
        }
        
        return cleaned;
    }
}
