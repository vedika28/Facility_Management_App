/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
/**
 *
 * @author vedik
 */
package servlets;

import java.io.IOException;
import java.io.PrintWriter;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import utilities.DatabaseConnection;
import utilities.PasswordHash;

public class AdminServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) {
            action = "viewFacilities"; // default action
        }

        switch (action) {
            case "addFacility":
                handleAddFacility(request, response);
                break;
            case "editFacility":
                handleEditFacility(request, response);
                break;
            case "removeFacility":
                handleRemoveFacility(request, response);
                break;
            case "addNotice":
                handleAddNotice(request, response);
                break;
            case "editNotice":
                handleEditNotice(request, response);
                break;
            case "removeNotice":
                handleRemoveNotice(request, response);
                break;
            case "updateProfile":
                handleUpdateProfile(request, response);
                break;
            case "changePassword":
                handleChangePassword(request, response);
                break;
            case "logout":
                handleLogout(request, response);
                break;
            case "downloadLogs":
                handleDownloadLogs(request, response);
                break;
            case "changeAdminId":
                handleChangeAdminId(request, response);
                break;

            default:
                response.sendRedirect("AdminDashboard.jsp");
                break;
        }
    }

    private void handleAddFacility(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String name = request.getParameter("facilityName");
        String description = request.getParameter("description");
        int maxDuration = Integer.parseInt(request.getParameter("maxDuration"));
        int ageRestriction = Integer.parseInt(request.getParameter("minAge"));
        String openingTime = request.getParameter("openingTime");
        String closingTime = request.getParameter("closingTime");
        String clubId = (String) request.getSession().getAttribute("clubId");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String insertFacilityQuery = "INSERT INTO facilities (name, description, maxDuration, ageRestriction, openingTime, closingTime, clubId) VALUES (?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(insertFacilityQuery);
            pstmt.setString(1, name);
            pstmt.setString(2, description);
            pstmt.setInt(3, maxDuration);
            pstmt.setInt(4, ageRestriction);
            pstmt.setString(5, openingTime);
            pstmt.setString(6, closingTime);
            pstmt.setString(7, clubId);
            pstmt.executeUpdate();
            response.sendRedirect("AdminDashboard.jsp");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("addFacility.jsp");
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

    private void handleEditFacility(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String name = request.getParameter("name");
        String description = request.getParameter("description");
        int maxDuration = Integer.parseInt(request.getParameter("maxDuration"));
        int ageRestriction = Integer.parseInt(request.getParameter("ageRestriction"));
        String openingTime = request.getParameter("openingTime");
        String closingTime = request.getParameter("closingTime");
        String clubId = (String) request.getSession().getAttribute("clubId");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String updateFacilityQuery = "UPDATE facilities SET name = ?, description = ?, maxDuration = ?, ageRestriction = ?, openingTime = ?, closingTime = ? WHERE id = ? AND clubId = ?";
            pstmt = conn.prepareStatement(updateFacilityQuery);
            pstmt.setString(1, name);
            pstmt.setString(2, description);
            pstmt.setInt(3, maxDuration);
            pstmt.setInt(4, ageRestriction);
            pstmt.setString(5, openingTime);
            pstmt.setString(6, closingTime);
            pstmt.setInt(7, id);
            pstmt.setString(8, clubId);
            pstmt.executeUpdate();
            response.sendRedirect("AdminDashboard.jsp");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("editFacility.jsp");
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

    private void handleRemoveFacility(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String clubId = (String) request.getSession().getAttribute("clubId");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String deleteFacilityQuery = "DELETE FROM facilities WHERE id = ? AND clubId = ?";
            pstmt = conn.prepareStatement(deleteFacilityQuery);
            pstmt.setInt(1, id);
            pstmt.setString(2, clubId);
            pstmt.executeUpdate();
            response.sendRedirect("AdminDashboard.jsp");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("AdminDashboard.jsp");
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

    private void handleAddNotice(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String heading = request.getParameter("heading");
        String message = request.getParameter("message");
        String clubId = (String) request.getSession().getAttribute("clubId");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String insertNoticeQuery = "INSERT INTO notices (heading, message, clubId) VALUES (?, ?, ?)";
            pstmt = conn.prepareStatement(insertNoticeQuery);
            pstmt.setString(1, heading);
            pstmt.setString(2, message);
            pstmt.setString(3, clubId);
            pstmt.executeUpdate();
            response.sendRedirect("AdminDashboard.jsp");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("addNotice.jsp");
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

    private void handleEditNotice(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String heading = request.getParameter("heading");
        String message = request.getParameter("message");
        String clubId = (String) request.getSession().getAttribute("clubId");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String updateNoticeQuery = "UPDATE notices SET heading = ?, message = ? WHERE id = ? AND clubId = ?";
            pstmt = conn.prepareStatement(updateNoticeQuery);
            pstmt.setString(1, heading);
            pstmt.setString(2, message);
            pstmt.setInt(3, id);
            pstmt.setString(4, clubId);
            pstmt.executeUpdate();
            response.sendRedirect("AdminDashboard.jsp");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("editNotice.jsp");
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

    private void handleRemoveNotice(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String clubId = (String) request.getSession().getAttribute("clubId");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String deleteNoticeQuery = "DELETE FROM notices WHERE id = ? AND clubId = ?";
            pstmt = conn.prepareStatement(deleteNoticeQuery);
            pstmt.setInt(1, id);
            pstmt.setString(2, clubId);
            pstmt.executeUpdate();
            response.sendRedirect("AdminDashboard.jsp");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("AdminDashboard.jsp");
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

    private void handleUpdateProfile(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = (String) request.getSession().getAttribute("username");
        String newUsername = request.getParameter("newUsername");
        String newPassword = request.getParameter("newPassword");
        String newClubId = request.getParameter("newClubId");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            String updateAdminQuery = "UPDATE users SET username = ?, password = ?, clubId = ? WHERE username = ?";
            pstmt = conn.prepareStatement(updateAdminQuery);
            pstmt.setString(1, newUsername);
            pstmt.setString(2, newPassword);
            pstmt.setString(3, newClubId);
            pstmt.setString(4, username);
            pstmt.executeUpdate();
            request.getSession().setAttribute("username", newUsername);
            request.getSession().setAttribute("clubId", newClubId);
            response.sendRedirect("AdminDashboard.jsp");
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("adminProfile.jsp");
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

    private void handleLogout(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getSession().invalidate();
        response.sendRedirect("index.html");
    }

    private void handleDownloadLogs(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String format = request.getParameter("format");
        String clubId = (String) request.getSession().getAttribute("clubId");

        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=\"facility_logs." + format + "\"");

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try (PrintWriter writer = response.getWriter()) {
            conn = DatabaseConnection.getConnection();
            String query = "SELECT f.name AS facilityName, b.username, b.slotDate, b.slotStartTime, b.slotEndTime FROM bookings b JOIN facilities f ON b.facilityId = f.id WHERE f.clubId = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, clubId);
            rs = pstmt.executeQuery();

            writer.println("Facility Name,Username,Slot Date,Slot Start Time,Slot End Time");
            while (rs != null && rs.next()) {
                writer.println(rs.getString("facilityName") + "," + rs.getString("username") + "," + rs.getString("slotDate") + "," + rs.getString("slotStartTime") + "," + rs.getString("slotEndTime"));
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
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

        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect("changePassword.jsp?error=passwordMismatch");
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
                String storedPassword = rs.getString("password");
                if (PasswordHash.checkPassword(currentPassword, storedPassword)) {
                    String hashedPassword = PasswordHash.hashPassword(newPassword);
                    query = "UPDATE users SET password = ? WHERE username = ?";
                    pstmt = conn.prepareStatement(query);
                    pstmt.setString(1, hashedPassword);
                    pstmt.setString(2, username);
                    pstmt.executeUpdate();
                    response.sendRedirect("adminProfile.jsp?success=passwordChanged");
                } else {
                    response.sendRedirect("changePassword.jsp?error=invalidCurrentPassword");
                }
            } else {
                response.sendRedirect("changePassword.jsp?error=userNotFound");
            }
        } catch (SQLException | ClassNotFoundException | NoSuchAlgorithmException e) {
            e.printStackTrace();
            response.sendRedirect("changePassword.jsp?error=databaseError");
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

    private void handleChangeAdminId(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String currentAdminId = (String) request.getSession().getAttribute("adminId");
        if (currentAdminId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String oldAdminId = request.getParameter("oldAdminId");
        String newAdminId = request.getParameter("newAdminId");
        String confirmAdminId = request.getParameter("confirmAdminId");

        if (!newAdminId.equals(confirmAdminId)) {
            response.sendRedirect("changeAdminId.jsp?error=idsMismatch");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();
            String query = "SELECT adminId FROM admins WHERE adminId = ? AND adminId = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, oldAdminId);
            pstmt.setString(2, currentAdminId);
            rs = pstmt.executeQuery();
            if (rs != null && rs.next()) {
                query = "UPDATE admins SET adminId = ? WHERE adminId = ?";
                pstmt = conn.prepareStatement(query);
                pstmt.setString(1, newAdminId);
                pstmt.setString(2, oldAdminId);
                pstmt.executeUpdate();
                request.getSession().setAttribute("adminId", newAdminId);
                response.sendRedirect("adminProfile.jsp?success=idChanged");
            } else {
                response.sendRedirect("changeAdminId.jsp?error=invalidOldAdminId");
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "An error occurred while changing the admin ID.");
            request.getRequestDispatcher("changeAdminId.jsp").forward(request, response);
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
}
