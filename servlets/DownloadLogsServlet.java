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
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import utilities.DatabaseConnection;

public class DownloadLogsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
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
            String query = "SELECT f.name AS facilityName, b.username, b.slotDate, b.slotStartTime, b.slotEndTime "
                    + "FROM bookings b JOIN facilities f ON b.facilityId = f.id "
                    + "WHERE f.clubId = ?";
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
}
