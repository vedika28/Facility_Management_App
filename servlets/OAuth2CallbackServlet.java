/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
/**
 *
 * @author vedik
 */
package servlets;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;

public class OAuth2CallbackServlet extends HttpServlet {

    private static final String CLIENT_ID = "40896454393-d3ac2g2js8nv51ke8svfmhfenvhbskb9.apps.googleusercontent.com";
    private static final String CLIENT_SECRET = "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";
    private static final String REDIRECT_URI = "http://localhost:8080/oauth2callback";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String code = req.getParameter("code");
        if (code != null) {
            String tokenUrl = "https://oauth2.googleapis.com/token";
            URL url = new URL(tokenUrl);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");
            conn.setDoOutput(true);

            String postData = "code=" + code
                    + "&client_id=" + CLIENT_ID
                    + "&client_secret=" + CLIENT_SECRET
                    + "&redirect_uri=" + REDIRECT_URI
                    + "&grant_type=authorization_code";
            try (OutputStream os = conn.getOutputStream()) {
                os.write(postData.getBytes());
                os.flush();
            }

            BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            String inputLine;
            StringBuffer response = new StringBuffer();
            while ((inputLine = in.readLine()) != null) {
                response.append(inputLine);
            }
            in.close();

            // Manually parse the JSON response to get the access token
            String accessToken = parseJsonForAccessToken(response.toString());

            // Store the access token in the session
            req.getSession().setAttribute("access_token", accessToken);
            resp.getWriter().write("Authorization successful. You can close this window.");
        } else {
            resp.getWriter().write("Authorization failed.");
        }
    }

    private String parseJsonForAccessToken(String json) {
        String tokenKey = "\"access_token\":\"";
        int startIndex = json.indexOf(tokenKey) + tokenKey.length();
        int endIndex = json.indexOf("\"", startIndex);
        return json.substring(startIndex, endIndex);
    }
}
