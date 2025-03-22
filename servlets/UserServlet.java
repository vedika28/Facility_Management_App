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

public class UserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) {
            action = "login"; // default action
        }

        switch (action) {
            case "signup":
                handleSignup(request, response);
                break;
            case "login":
                handleLogin(request, response);
                break;
            default:
                response.sendRedirect("login.jsp");
                break;
        }
    }

    private void handleSignup(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String role = request.getParameter("role");
        String clubId = request.getParameter("clubId");

        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "Passwords do not match");
            RequestDispatcher dispatcher = request.getRequestDispatcher("signup.jsp");
            dispatcher.forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();

            /*
            // Check if the clubId exists
            String checkClubIdQuery = "SELECT COUNT(*) FROM admins WHERE clubId = ?";
            pstmt = conn.prepareStatement(checkClubIdQuery);
            pstmt.setString(1, clubId);
            rs = pstmt.executeQuery();
            if (rs.next() && rs.getInt(1) == 0) {
                request.setAttribute("error", "Invalid club ID");
                RequestDispatcher dispatcher = request.getRequestDispatcher("signup.jsp");
                dispatcher.forward(request, response);
                return;
            }*/
            // Check if the username already exists
            String checkUserQuery = "SELECT COUNT(*) FROM users WHERE username = ?";
            pstmt = conn.prepareStatement(checkUserQuery);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();
            if (rs.next() && rs.getInt(1) > 0) {
                request.setAttribute("error", "Username already exists");
                RequestDispatcher dispatcher = request.getRequestDispatcher("signup.jsp");
                dispatcher.forward(request, response);
                return;
            } else {
                // Insert the new user
                String insertUserQuery = "INSERT INTO users (username, password, role, clubId) VALUES (?, ?, ?, ?)";
                pstmt = conn.prepareStatement(insertUserQuery);
                pstmt.setString(1, username);
                pstmt.setString(2, password);
                pstmt.setString(3, role);
                pstmt.setString(4, clubId);
                pstmt.executeUpdate();

                if ("admin".equals(role)) {
                    String adminId = request.getParameter("adminId");
                    String clubName = request.getParameter("clubName");
                    String insertAdminQuery = "INSERT INTO admins (username, adminId, clubName, clubId) VALUES (?, ?, ?, ?)";
                    pstmt = conn.prepareStatement(insertAdminQuery);
                    pstmt.setString(1, username);
                    pstmt.setString(2, adminId);
                    pstmt.setString(3, clubName);
                    pstmt.setString(4, clubId);
                    pstmt.executeUpdate();
                } else if ("resident".equals(role)) {
                    String flatNo = request.getParameter("flatNo");
                    int age = Integer.parseInt(request.getParameter("age"));
                    String insertResidentQuery = "INSERT INTO residents (username, flatNo, age, clubId) VALUES (?, ?, ?, ?)";
                    pstmt = conn.prepareStatement(insertResidentQuery);
                    pstmt.setString(1, username);
                    pstmt.setString(2, flatNo);
                    pstmt.setInt(3, age);
                    pstmt.setString(4, clubId);
                    pstmt.executeUpdate();
                    String checkClubIdQuery = "SELECT COUNT(*) FROM admins WHERE clubId = ?";
                    pstmt = conn.prepareStatement(checkClubIdQuery);
                    pstmt.setString(1, clubId);
                    rs = pstmt.executeQuery();
                    if (rs.next() && rs.getInt(1) == 0) {
                        request.setAttribute("error", "Invalid club ID");
                        RequestDispatcher dispatcher = request.getRequestDispatcher("signup.jsp");
                        dispatcher.forward(request, response);
                        return;
                    }
                }
                response.sendRedirect("login.jsp");
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("signup.jsp");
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

    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String clubId = request.getParameter("clubId");
        String role = request.getParameter("role");

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();
            String loginQuery = "SELECT password, role, clubId FROM users WHERE username = ?";
            pstmt = conn.prepareStatement(loginQuery);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();
            if (rs.next() && rs.getString("password").equals(password) && rs.getString("role").equals(role) && rs.getString("clubId").equals(clubId)) {
                // Login successful
                request.getSession().setAttribute("username", username);
                request.getSession().setAttribute("role", role);
                request.getSession().setAttribute("clubId", clubId);

                if ("admin".equals(role)) {
                    // Fetch and set adminId in session
                    String adminIdQuery = "SELECT adminId FROM admins WHERE username = ?";
                    pstmt = conn.prepareStatement(adminIdQuery);
                    pstmt.setString(1, username);
                    ResultSet adminRs = pstmt.executeQuery();
                    if (adminRs.next()) {
                        String adminId = adminRs.getString("adminId");
                        request.getSession().setAttribute("adminId", adminId);
                    }
                    adminRs.close();
                    response.sendRedirect("AdminDashboard.jsp");
                } else if ("resident".equals(role)) {
                    response.sendRedirect("ResidentDashboard.jsp");
                }
            } else {
                request.setAttribute("error", "Invalid credentials or role");
                RequestDispatcher dispatcher = request.getRequestDispatcher("login.jsp");
                dispatcher.forward(request, response);
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Internal Server Error");
            RequestDispatcher dispatcher = request.getRequestDispatcher("login.jsp");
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
}
