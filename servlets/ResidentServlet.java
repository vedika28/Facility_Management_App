/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
/**
 *
 * @author vedik
 */
package servlets;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.Date;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import utilities.DatabaseConnection;
import utilities.PasswordHash;

public class ResidentServlet extends HttpServlet {

    /*@Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) {
            action = "viewFacilities"; // default action
        }

        switch (action) {
            case "bookFacility":
                handleBookFacility(request, response);
                break;
            case "editBooking":
                handleEditBooking(request, response);
                break;
            case "cancelBooking":
                handleCancelBooking(request, response);
                break;
            case "acceptInvite":
                handleInviteStatus(request, response, "accepted");
                break;
            case "denyInvite":
                handleInviteStatus(request, response, "denied");
                break;
            case "ignoreInvite":
                handleInviteStatus(request, response, "pending");
                break;
            case "changePassword":
                handleChangePassword(request, response);
                break;
            case "changeAge":
                handleChangeAge(request, response);
                break;
            case "changeFlatNo":
                handleChangeFlatNo(request, response);
                break;

            default:
                response.sendRedirect("ResidentDashboard.jsp");
                break;
        }
    }

    private void handleBookFacility(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = (String) request.getSession().getAttribute("username");
        int facilityId = Integer.parseInt(request.getParameter("facilityId"));
        String slotDate = request.getParameter("slotDate");
        String slotStartTime = request.getParameter("slotStartTime");
        String slotEndTime = request.getParameter("slotEndTime");
        String inviteUsername = request.getParameter("inviteUsername");
        String inviteMessage = request.getParameter("inviteMessage");

        // Get the current date
        Date currentDate = new Date();
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
        String formattedCurrentDate = dateFormat.format(currentDate);

        // Check if the slotDate is before the current date
        if (slotDate.compareTo(formattedCurrentDate) < 0) {
            request.setAttribute("error", "Bookings cannot be made for past dates.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
            dispatcher.forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();

            // Check if the booking duration exceeds the max duration
            String query = "SELECT maxDuration, openingTime, closingTime FROM facilities WHERE id = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, facilityId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                int maxDuration = rs.getInt("maxDuration");
                String openingTime = rs.getString("openingTime");
                String closingTime = rs.getString("closingTime");

                // Validate the start and end times against opening and closing times
                if (slotStartTime.compareTo(openingTime) < 0 || slotEndTime.compareTo(closingTime) > 0) {
                    request.setAttribute("error", "Booking times must be within the facility's operating hours.");
                    RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                    dispatcher.forward(request, response);
                    return;
                }

                // Validate the booking duration
                long start = new SimpleDateFormat("HH:mm").parse(slotStartTime).getTime();
                long end = new SimpleDateFormat("HH:mm").parse(slotEndTime).getTime();
                long duration = (end - start) / (1000 * 60); // duration in minutes

                if (duration > maxDuration) {
                    request.setAttribute("error", "The booking duration exceeds the maximum allowed duration.");
                    RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                    dispatcher.forward(request, response);
                    return;
                }

                // Check for overlapping bookings
                String overlapQuery = "SELECT COUNT(*) FROM bookings WHERE facilityId = ? AND slotDate = ? AND ((slotStartTime < ? AND slotEndTime > ?) OR (slotStartTime < ? AND slotEndTime > ?) OR (slotStartTime >= ? AND slotEndTime <= ?))";
                pstmt = conn.prepareStatement(overlapQuery);
                pstmt.setInt(1, facilityId);
                pstmt.setString(2, slotDate);
                pstmt.setString(3, slotStartTime);
                pstmt.setString(4, slotStartTime);
                pstmt.setString(5, slotEndTime);
                pstmt.setString(6, slotEndTime);
                pstmt.setString(7, slotStartTime);
                pstmt.setString(8, slotEndTime);
                rs = pstmt.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    request.setAttribute("error", "The selected time slot overlaps with an existing booking.");
                    RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                    dispatcher.forward(request, response);
                    return;
                }

                // Insert the booking
                String bookFacilityQuery = "INSERT INTO bookings (username, facilityId, slotDate, slotStartTime, slotEndTime) VALUES (?, ?, ?, ?, ?)";
                pstmt = conn.prepareStatement(bookFacilityQuery);
                pstmt.setString(1, username);
                pstmt.setInt(2, facilityId);
                pstmt.setString(3, slotDate);
                pstmt.setString(4, slotStartTime);
                pstmt.setString(5, slotEndTime);
                pstmt.executeUpdate();

                // Insert the invite if provided
                if (inviteUsername != null && !inviteUsername.isEmpty()) {
                    // Verify if the invited resident exists in the same club ID
                    String clubIdQuery = "SELECT clubId FROM users WHERE username = ?";
                    pstmt = conn.prepareStatement(clubIdQuery);
                    pstmt.setString(1, inviteUsername);
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        String inviteClubId = rs.getString("clubId");
                        String currentClubId = (String) request.getSession().getAttribute("clubId");
                        if (!inviteClubId.equals(currentClubId)) {
                            request.setAttribute("error", "The invited resident does not belong to the same club.");
                            RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                            dispatcher.forward(request, response);
                            return;
                        }
                    } else {
                        request.setAttribute("error", "The invited resident does not exist.");
                        RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                        dispatcher.forward(request, response);
                        return;
                    }

                    String bookingIdQuery = "SELECT id FROM bookings WHERE username = ? AND facilityId = ? AND slotDate = ? AND slotStartTime = ? AND slotEndTime = ?";
                    pstmt = conn.prepareStatement(bookingIdQuery);
                    pstmt.setString(1, username);
                    pstmt.setInt(2, facilityId);
                    pstmt.setString(3, slotDate);
                    pstmt.setString(4, slotStartTime);
                    pstmt.setString(5, slotEndTime);
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        int bookingId = rs.getInt("id");
                        String inviteQuery = "INSERT INTO invites (senderUsername, receiverUsername, bookingId, message) VALUES (?, ?, ?, ?)";
                        pstmt = conn.prepareStatement(inviteQuery);
                        pstmt.setString(1, username);
                        pstmt.setString(2, inviteUsername);
                        pstmt.setInt(3, bookingId);
                        pstmt.setString(4, inviteMessage);
                        pstmt.executeUpdate();
                    }
                }

                // Google Calendar integration
                String accessToken = (String) request.getSession().getAttribute("access_token");
                if (accessToken == null) {
                    response.sendRedirect("redirectToOAuth");
                    return;
                }

                // Create calendar event
                String summary = "Facility Booking: " + facilityId;
                String description = "Booking by " + username;
                String location = "Facility ID: " + facilityId;
                String startDateTime = slotDate + "T" + slotStartTime + ":00";
                String endDateTime = slotDate + "T" + slotEndTime + ":00";

                try {
                    createCalendarEvent(accessToken, summary, description, location, startDateTime, endDateTime);
                } catch (IOException e) {
                    e.printStackTrace();
                }

                response.sendRedirect("ResidentDashboard.jsp");
            }
        } catch (SQLException | ClassNotFoundException | java.text.ParseException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
            dispatcher.forward(request, response);
        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
                if (pstmt != null) {
                    pstmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void createCalendarEvent(String accessToken, String summary, String description, String location, String startDateTime, String endDateTime)
            throws IOException {
        String url = "https://www.googleapis.com/calendar/v3/calendars/primary/events";
        URL obj = new URL(url);
        HttpURLConnection conn = (HttpURLConnection) obj.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Authorization", "Bearer " + accessToken);
        conn.setRequestProperty("Content-Type", "application/json");

        // Create JSON string manually
        String event = "{"
                + "\"summary\": \"" + summary + "\","
                + "\"location\": \"" + location + "\","
                + "\"description\": \"" + description + "\","
                + "\"start\": {\"dateTime\": \"" + startDateTime + "\", \"timeZone\": \"America/Los_Angeles\"},"
                + "\"end\": {\"dateTime\": \"" + endDateTime + "\", \"timeZone\": \"America/Los_Angeles\"}"
                + "}";

        conn.setDoOutput(true);
        try (OutputStream os = conn.getOutputStream()) {
            os.write(event.getBytes());
            os.flush();
        }

        int responseCode = conn.getResponseCode();
        if (responseCode == HttpURLConnection.HTTP_OK) {
            BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            String inputLine;
            StringBuffer response = new StringBuffer();
            while ((inputLine = in.readLine()) != null) {
                response.append(inputLine);
            }
            in.close();
            System.out.println("Event created: " + response.toString());
        } else {
            System.out.println("Failed to create event: HTTP error code : " + responseCode);
        }
    }*/

    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) {
            action = "viewFacilities"; // default action
        }

        switch (action) {
            case "bookFacility":
                handleBookFacility(request, response);
                break;
            case "editBooking":
                handleEditBooking(request, response);
                break;
            case "cancelBooking":
                handleCancelBooking(request, response);
                break;
            case "acceptInvite":
                handleInviteStatus(request, response, "accepted");
                break;
            case "denyInvite":
                handleInviteStatus(request, response, "denied");
                break;
            case "ignoreInvite":
                handleInviteStatus(request, response, "pending");
                break;
            case "changePassword":
                handleChangePassword(request, response);
                break;
            case "changeAge":
                handleChangeAge(request, response);
                break;
            case "changeFlatNo":
                handleChangeFlatNo(request, response);
                break;

            default:
                response.sendRedirect("ResidentDashboard.jsp");
                break;
        }
    }

    private void handleBookFacility(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = (String) request.getSession().getAttribute("username");
        int facilityId = Integer.parseInt(request.getParameter("facilityId"));
        String slotDate = request.getParameter("slotDate");
        String slotStartTime = request.getParameter("slotStartTime");
        String slotEndTime = request.getParameter("slotEndTime");
        String inviteUsername = request.getParameter("inviteUsername");
        String inviteMessage = request.getParameter("inviteMessage");

        // Get the current date
        Date currentDate = new Date();
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
        String formattedCurrentDate = dateFormat.format(currentDate);

        // Check if the slotDate is before the current date
        if (slotDate.compareTo(formattedCurrentDate) < 0) {
            request.setAttribute("error", "Bookings cannot be made for past dates.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
            dispatcher.forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();

            // Check if the booking duration exceeds the max duration
            String query = "SELECT maxDuration, openingTime, closingTime FROM facilities WHERE id = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, facilityId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                int maxDuration = rs.getInt("maxDuration");
                String openingTime = rs.getString("openingTime");
                String closingTime = rs.getString("closingTime");

                // Validate the start and end times against opening and closing times
                if (slotStartTime.compareTo(openingTime) < 0 || slotEndTime.compareTo(closingTime) > 0) {
                    request.setAttribute("error", "Booking times must be within the facility's operating hours.");
                    RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                    dispatcher.forward(request, response);
                    return;
                }

                // Validate the booking duration
                long start = new SimpleDateFormat("HH:mm").parse(slotStartTime).getTime();
                long end = new SimpleDateFormat("HH:mm").parse(slotEndTime).getTime();
                long duration = (end - start) / (1000 * 60); // duration in minutes

                if (duration > maxDuration) {
                    request.setAttribute("error", "The booking duration exceeds the maximum allowed duration.");
                    RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                    dispatcher.forward(request, response);
                    return;
                }

                // Check for overlapping bookings
                String overlapQuery = "SELECT COUNT(*) FROM bookings WHERE facilityId = ? AND slotDate = ? AND ((slotStartTime < ? AND slotEndTime > ?) OR (slotStartTime < ? AND slotEndTime > ?) OR (slotStartTime >= ? AND slotEndTime <= ?))";
                pstmt = conn.prepareStatement(overlapQuery);
                pstmt.setInt(1, facilityId);
                pstmt.setString(2, slotDate);
                pstmt.setString(3, slotStartTime);
                pstmt.setString(4, slotStartTime);
                pstmt.setString(5, slotEndTime);
                pstmt.setString(6, slotEndTime);
                pstmt.setString(7, slotStartTime);
                pstmt.setString(8, slotEndTime);
                rs = pstmt.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    request.setAttribute("error", "The selected time slot overlaps with an existing booking.");
                    RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                    dispatcher.forward(request, response);
                    return;
                }

                // Insert the booking
                String bookFacilityQuery = "INSERT INTO bookings (username, facilityId, slotDate, slotStartTime, slotEndTime) VALUES (?, ?, ?, ?, ?)";
                pstmt = conn.prepareStatement(bookFacilityQuery);
                pstmt.setString(1, username);
                pstmt.setInt(2, facilityId);
                pstmt.setString(3, slotDate);
                pstmt.setString(4, slotStartTime);
                pstmt.setString(5, slotEndTime);
                pstmt.executeUpdate();

                // Insert the invite if provided
                if (inviteUsername != null && !inviteUsername.isEmpty()) {
                    // Verify if the invited resident exists in the same club ID
                    String clubIdQuery = "SELECT clubId FROM users WHERE username = ?";
                    pstmt = conn.prepareStatement(clubIdQuery);
                    pstmt.setString(1, inviteUsername);
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        String inviteClubId = rs.getString("clubId");
                        String currentClubId = (String) request.getSession().getAttribute("clubId");
                        if (!inviteClubId.equals(currentClubId)) {
                            request.setAttribute("error", "The invited resident does not belong to the same club.");
                            RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                            dispatcher.forward(request, response);
                            return;
                        }
                    } else {
                        request.setAttribute("error", "The invited resident does not exist.");
                        RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
                        dispatcher.forward(request, response);
                        return;
                    }

                    String bookingIdQuery = "SELECT id FROM bookings WHERE username = ? AND facilityId = ? AND slotDate = ? AND slotStartTime = ? AND slotEndTime = ?";
                    pstmt = conn.prepareStatement(bookingIdQuery);
                    pstmt.setString(1, username);
                    pstmt.setInt(2, facilityId);
                    pstmt.setString(3, slotDate);
                    pstmt.setString(4, slotStartTime);
                    pstmt.setString(5, slotEndTime);
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        int bookingId = rs.getInt("id");
                        String inviteQuery = "INSERT INTO invites (senderUsername, receiverUsername, bookingId, message) VALUES (?, ?, ?, ?)";
                        pstmt = conn.prepareStatement(inviteQuery);
                        pstmt.setString(1, username);
                        pstmt.setString(2, inviteUsername);
                        pstmt.setInt(3, bookingId);
                        pstmt.setString(4, inviteMessage);
                        pstmt.executeUpdate();
                    }
                }

                response.sendRedirect("ResidentDashboard.jsp");
            }
        } catch (SQLException | ClassNotFoundException | java.text.ParseException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("bookFacility.jsp?facilityId=" + facilityId);
            dispatcher.forward(request, response);
        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
                if (pstmt != null) {
                    pstmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
     
    private void handleEditBooking(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int bookingId = Integer.parseInt(request.getParameter("bookingId"));
        String slotDate = request.getParameter("slotDate");
        String slotStartTime = request.getParameter("slotStartTime");
        String slotEndTime = request.getParameter("slotEndTime");

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();
            String query = "SELECT facilityId FROM bookings WHERE id = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, bookingId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                int facilityId = rs.getInt("facilityId");

                // Check if the booking duration exceeds the max duration
                query = "SELECT maxDuration, openingTime, closingTime FROM facilities WHERE id = ?";
                pstmt = conn.prepareStatement(query);
                pstmt.setInt(1, facilityId);
                rs = pstmt.executeQuery();
                if (rs.next()) {
                    int maxDuration = rs.getInt("maxDuration");
                    String openingTime = rs.getString("openingTime");
                    String closingTime = rs.getString("closingTime");

                    // Validate the start and end times against opening and closing times
                    if (slotStartTime.compareTo(openingTime) < 0 || slotEndTime.compareTo(closingTime) > 0) {
                        request.setAttribute("error", "Booking times must be within the facility's operating hours.");
                        RequestDispatcher dispatcher = request.getRequestDispatcher("editBooking.jsp?bookingId=" + bookingId);
                        dispatcher.forward(request, response);
                        return;
                    }

                    // Validate the booking duration
                    long start = new java.text.SimpleDateFormat("HH:mm").parse(slotStartTime).getTime();
                    long end = new java.text.SimpleDateFormat("HH:mm").parse(slotEndTime).getTime();
                    long duration = (end - start) / (1000 * 60); // duration in minutes

                    if (duration > maxDuration) {
                        request.setAttribute("error", "The booking duration exceeds the maximum allowed duration.");
                        RequestDispatcher dispatcher = request.getRequestDispatcher("editBooking.jsp?bookingId=" + bookingId);
                        dispatcher.forward(request, response);
                        return;
                    }

                    // Check for overlapping bookings
                    String overlapQuery = "SELECT COUNT(*) FROM bookings WHERE facilityId = ? AND slotDate = ? AND ((slotStartTime < ? AND slotEndTime > ?) OR (slotStartTime < ? AND slotEndTime > ?) OR (slotStartTime >= ? AND slotEndTime <= ?)) AND id != ?";
                    pstmt = conn.prepareStatement(overlapQuery);
                    pstmt.setInt(1, facilityId);
                    pstmt.setString(2, slotDate);
                    pstmt.setString(3, slotStartTime);
                    pstmt.setString(4, slotStartTime);
                    pstmt.setString(5, slotEndTime);
                    pstmt.setString(6, slotEndTime);
                    pstmt.setString(7, slotStartTime);
                    pstmt.setString(8, slotEndTime);
                    pstmt.setInt(9, bookingId);
                    rs = pstmt.executeQuery();
                    if (rs.next() && rs.getInt(1) > 0) {
                        request.setAttribute("error", "The selected time slot overlaps with an existing booking.");
                        RequestDispatcher dispatcher = request.getRequestDispatcher("editBooking.jsp?bookingId=" + bookingId);
                        dispatcher.forward(request, response);
                        return;
                    }

                    // Update the booking
                    String updateBookingQuery = "UPDATE bookings SET slotDate = ?, slotStartTime = ?, slotEndTime = ? WHERE id = ?";
                    pstmt = conn.prepareStatement(updateBookingQuery);
                    pstmt.setString(1, slotDate);
                    pstmt.setString(2, slotStartTime);
                    pstmt.setString(3, slotEndTime);
                    pstmt.setInt(4, bookingId);
                    pstmt.executeUpdate();
                    response.sendRedirect("ResidentDashboard.jsp");
                }
            }
        } catch (SQLException | ClassNotFoundException | java.text.ParseException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("editBooking.jsp?bookingId=" + bookingId);
            dispatcher.forward(request, response);
        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
                if (pstmt != null) {
                    pstmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void handleCancelBooking(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int bookingId = Integer.parseInt(request.getParameter("bookingId"));

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String deleteBookingQuery = "DELETE FROM bookings WHERE id = ?";
            pstmt = conn.prepareStatement(deleteBookingQuery);
            pstmt.setInt(1, bookingId);
            pstmt.executeUpdate();
            response.sendRedirect("ResidentDashboard.jsp");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("ResidentDashboard.jsp");
            dispatcher.forward(request, response);
        } finally {
            try {
                if (pstmt != null) {
                    pstmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void handleInviteStatus(HttpServletRequest request, HttpServletResponse response, String status)
            throws ServletException, IOException {
        int inviteId = Integer.parseInt(request.getParameter("inviteId"));

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();
            String updateInviteStatusQuery = "UPDATE invites SET status = ? WHERE id = ?";
            pstmt = conn.prepareStatement(updateInviteStatusQuery);
            pstmt.setString(1, status);
            pstmt.setInt(2, inviteId);
            pstmt.executeUpdate();

            if ("accepted".equals(status)) {
                // Get booking details for the invite
                String bookingQuery = "SELECT * FROM bookings WHERE id = (SELECT bookingId FROM invites WHERE id = ?)";
                pstmt = conn.prepareStatement(bookingQuery);
                pstmt.setInt(1, inviteId);
                rs = pstmt.executeQuery();
                if (rs.next()) {
                    int facilityId = rs.getInt("facilityId");
                    String slotDate = rs.getString("slotDate");
                    String slotStartTime = rs.getString("slotStartTime");
                    String slotEndTime = rs.getString("slotEndTime");
                    String receiverUsername = (String) request.getSession().getAttribute("username");

                    // Insert the booking for the invitee
                    String insertBookingQuery = "INSERT INTO bookings (username, facilityId, slotDate, slotStartTime, slotEndTime) VALUES (?, ?, ?, ?, ?)";
                    pstmt = conn.prepareStatement(insertBookingQuery);
                    pstmt.setString(1, receiverUsername);
                    pstmt.setInt(2, facilityId);
                    pstmt.setString(3, slotDate);
                    pstmt.setString(4, slotStartTime);
                    pstmt.setString(5, slotEndTime);
                    pstmt.executeUpdate();
                }
            }

            response.sendRedirect("ResidentDashboard.jsp");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("ResidentDashboard.jsp");
            dispatcher.forward(request, response);
        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
                if (pstmt != null) {
                    pstmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void handleChangePassword(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = (String) request.getSession().getAttribute("username");
        if (username == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String currentPassword = request.getParameter("currentPassword").trim();
        String newPassword = request.getParameter("newPassword").trim();
        String confirmPassword = request.getParameter("confirmPassword").trim();

        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect("ResidentDashboard.jsp?error=passwordMismatch");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();
            String query = "SELECT password FROM users WHERE username = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();
            if (rs != null && rs.next()) {
                String storedPassword = rs.getString("password").trim();
                System.out.println("Debug: currentPassword = '" + currentPassword + "'");
                System.out.println("Debug: storedPassword = '" + storedPassword + "'");
                if (currentPassword.equals(storedPassword)) {
                    query = "UPDATE users SET password = ? WHERE username = ?";
                    pstmt = conn.prepareStatement(query);
                    pstmt.setString(1, newPassword);
                    pstmt.setString(2, username);
                    pstmt.executeUpdate();
                    response.sendRedirect("ResidentDashboard.jsp?success=passwordChanged");
                } else {
                    response.sendRedirect("ResidentDashboard.jsp?error=invalidCurrentPassword");
                }
            } else {
                response.sendRedirect("ResidentDashboard.jsp?error=userNotFound");
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            response.sendRedirect("ResidentDashboard.jsp?error=databaseError");
        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
                if (pstmt != null) {
                    pstmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void handleChangeAge(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = (String) request.getSession().getAttribute("username");
        if (username == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String newAge = request.getParameter("newAge");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String query = "UPDATE residents SET age = ? WHERE username = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, newAge);
            pstmt.setString(2, username);
            pstmt.executeUpdate();
            response.sendRedirect("profile.jsp?success=ageChanged");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            response.sendRedirect("profile.jsp?error=databaseError");
        } finally {
            try {
                if (pstmt != null) {
                    pstmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void handleChangeFlatNo(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = (String) request.getSession().getAttribute("username");
        if (username == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String newFlatNo = request.getParameter("newFlatNo");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String query = "UPDATE residents SET flatNo = ? WHERE username = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, newFlatNo);
            pstmt.setString(2, username);
            pstmt.executeUpdate();
            response.sendRedirect("profile.jsp?success=flatNoChanged");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            response.sendRedirect("profile.jsp?error=databaseError");
        } finally {
            try {
                if (pstmt != null) {
                    pstmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}
