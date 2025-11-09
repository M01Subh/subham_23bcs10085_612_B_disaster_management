package com.disaster.model;

public class RescueTeam {
    private String id;
    private String name;
    private int members;
    private String location;
    private double latitude;
    private double longitude;
    private String status;
    private Integer assignedDisasterId;
    private String contact;

    public RescueTeam() {}

    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public int getMembers() { return members; }
    public void setMembers(int members) { this.members = members; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public double getLatitude() { return latitude; }
    public void setLatitude(double latitude) { this.latitude = latitude; }

    public double getLongitude() { return longitude; }
    public void setLongitude(double longitude) { this.longitude = longitude; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Integer getAssignedDisasterId() { return assignedDisasterId; }
    public void setAssignedDisasterId(Integer assignedDisasterId) { this.assignedDisasterId = assignedDisasterId; }

    public String getContact() { return contact; }
    public void setContact(String contact) { this.contact = contact; }
}
