/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
/**
 *
 * @author vedik
 */
/*

package servlets;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class WeatherServlet extends HttpServlet {

    private static final String API_KEY = "72b3fb12d109fc7732a89aaa5bfa822f"; // Replace with your actual API key
    private static final String WEATHER_API_URL = "http://api.openweathermap.org/data/2.5/weather";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String city = req.getParameter("city");
        if (city == null || city.isEmpty()) {
            city = "Noida"; // Default city
        }

        String apiUrl = WEATHER_API_URL + "?q=" + city + "&appid=" + API_KEY + "&units=metric";
        URL url = new URL(apiUrl);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("GET");

        int responseCode = conn.getResponseCode();
        if (responseCode == 200) {
            BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            String inputLine;
            StringBuilder response = new StringBuilder();
            while ((inputLine = in.readLine()) != null) {
                response.append(inputLine);
            }
            in.close();

            // Manually parse JSON response
            String jsonResponse = response.toString();
            String weatherDescription = extractValue(jsonResponse, "description");
            double temperature = Double.parseDouble(extractValue(jsonResponse, "temp"));
            double feelsLike = Double.parseDouble(extractValue(jsonResponse, "feels_like"));
            int humidity = Integer.parseInt(extractValue(jsonResponse, "humidity"));
            double windSpeed = Double.parseDouble(extractValue(jsonResponse, "speed"));

            // Forward the weather data to a JSP page
            req.setAttribute("city", city);
            req.setAttribute("weatherDescription", weatherDescription);
            req.setAttribute("temperature", temperature);
            req.setAttribute("feelsLike", feelsLike);
            req.setAttribute("humidity", humidity);
            req.setAttribute("windSpeed", windSpeed);
            req.setAttribute("errorMessage", null); // Clear any previous error messages
            req.getRequestDispatcher("weather.jsp").forward(req, resp);
        } else if (responseCode == 404) {
            // City not found
            req.setAttribute("errorMessage", "City not found. Please check the name and try again.");
            req.getRequestDispatcher("weather.jsp").forward(req, resp);
        } else {
            // Other API errors
            req.setAttribute("errorMessage", "API error. Please try again later.");
            req.getRequestDispatcher("weather.jsp").forward(req, resp);
        }
    }

    private String extractValue(String json, String key) {
        String regex = "\"" + key + "\":\"?(\\d*\\.?\\d+)\"?";
        Pattern pattern = Pattern.compile(regex);
        Matcher matcher = pattern.matcher(json);
        if (matcher.find()) {
            return matcher.group(1);
        }
        return "";
    }
}
 
package servlets;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class WeatherServlet extends HttpServlet {

    private static final String API_KEY = "72b3fb12d109fc7732a89aaa5bfa822f"; // Replace with your actual API key
    private static final String WEATHER_API_URL = "http://api.openweathermap.org/data/2.5/weather";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String location = req.getParameter("location");
        if (location == null || location.isEmpty()) {
            location = "Noida"; // Default location
        }

        String apiUrl = buildApiUrl(location);
        URL url = new URL(apiUrl);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("GET");

        int responseCode = conn.getResponseCode();
        if (responseCode == 200) {
            BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            String inputLine;
            StringBuilder response = new StringBuilder();
            while ((inputLine = in.readLine()) != null) {
                response.append(inputLine);
            }
            in.close();

            // Manually parse JSON response
            String jsonResponse = response.toString();
            String weatherDescription = extractValue(jsonResponse, "description");
            double temperature = Double.parseDouble(extractValue(jsonResponse, "temp"));
            double feelsLike = Double.parseDouble(extractValue(jsonResponse, "feels_like"));
            int humidity = Integer.parseInt(extractValue(jsonResponse, "humidity"));
            double windSpeed = Double.parseDouble(extractValue(jsonResponse, "speed"));

            // Forward the weather data to a JSP page
            req.setAttribute("location", location);
            req.setAttribute("weatherDescription", weatherDescription);
            req.setAttribute("temperature", temperature);
            req.setAttribute("feelsLike", feelsLike);
            req.setAttribute("humidity", humidity);
            req.setAttribute("windSpeed", windSpeed);
            req.setAttribute("errorMessage", null); // Clear any previous error messages
            req.getRequestDispatcher("weather.jsp").forward(req, resp);
        } else if (responseCode == 404) {
            // City not found
            req.setAttribute("errorMessage", "Location not found. Please check the name and try again.");
            req.getRequestDispatcher("weather.jsp").forward(req, resp);
        } else {
            // Other API errors
            req.setAttribute("errorMessage", "API error. Please try again later.");
            req.getRequestDispatcher("weather.jsp").forward(req, resp);
        }
    }

    private String buildApiUrl(String location) {
        if (location.matches("^-?\\d+(\\.\\d+)?,-?\\d+(\\.\\d+)?$")) { // Coordinates
            String[] coords = location.split(",");
            return WEATHER_API_URL + "?lat=" + coords[0] + "&lon=" + coords[1] + "&appid=" + API_KEY + "&units=metric";
        } else if (location.matches("\\d{5}")) { // Postal code
            return WEATHER_API_URL + "?zip=" + location + "&appid=" + API_KEY + "&units=metric";
        } else { // City name
            return WEATHER_API_URL + "?q=" + location + "&appid=" + API_KEY + "&units=metric";
        }
    }

    private String extractValue(String json, String key) {
        String regex = "\"" + key + "\":\"?(\\d*\\.?\\d+)\"?";
        Pattern pattern = Pattern.compile(regex);
        Matcher matcher = pattern.matcher(json);
        if (matcher.find()) {
            return matcher.group(1);
        }
        return "";
    }
}

 */
package servlets;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class WeatherServlet extends HttpServlet {

    private static final String API_KEY = "72b3fb12d109fc7732a89aaa5bfa822f"; // Replace with your actual API key
    private static final String WEATHER_API_URL = "http://api.openweathermap.org/data/2.5/weather";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String location = req.getParameter("location");
        if (location == null || location.isEmpty()) {
            location = "Noida"; // Default location
        }

        String apiUrl = buildApiUrl(location);
        URL url = new URL(apiUrl);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("GET");

        int responseCode = conn.getResponseCode();
        if (responseCode == 200) {
            BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            String inputLine;
            StringBuilder response = new StringBuilder();
            while ((inputLine = in.readLine()) != null) {
                response.append(inputLine);
            }
            in.close();

            // Manually parse JSON response
            String jsonResponse = response.toString();
            String weatherDescription = extractValue(jsonResponse, "description");
            double temperature = Double.parseDouble(extractValue(jsonResponse, "temp"));
            double feelsLike = Double.parseDouble(extractValue(jsonResponse, "feels_like"));
            int humidity = Integer.parseInt(extractValue(jsonResponse, "humidity"));
            double windSpeed = Double.parseDouble(extractValue(jsonResponse, "speed"));
            String cityName = extractValue(jsonResponse, "name");

            // Forward the weather data to a JSP page
            req.setAttribute("city", cityName);
            req.setAttribute("weatherDescription", weatherDescription);
            req.setAttribute("temperature", temperature);
            req.setAttribute("feelsLike", feelsLike);
            req.setAttribute("humidity", humidity);
            req.setAttribute("windSpeed", windSpeed);
            req.setAttribute("errorMessage", null); // Clear any previous error messages
            req.getRequestDispatcher("weather.jsp").forward(req, resp);
        } else if (responseCode == 404) {
            // City not found
            req.setAttribute("errorMessage", "Location not found. Please check the name and try again.");
            req.getRequestDispatcher("weather.jsp").forward(req, resp);
        } else {
            // Other API errors
            req.setAttribute("errorMessage", "API error. Please try again later.");
            req.getRequestDispatcher("weather.jsp").forward(req, resp);
        }
    }

    private String buildApiUrl(String location) {
        if (location.matches("^-?\\d+(\\.\\d+)?,-?\\d+(\\.\\d+)?$")) { // Coordinates
            String[] coords = location.split(",");
            return WEATHER_API_URL + "?lat=" + coords[0] + "&lon=" + coords[1] + "&appid=" + API_KEY + "&units=metric";
        } else if (location.matches("\\d{5}")) { // Postal code
            return WEATHER_API_URL + "?zip=" + location + "&appid=" + API_KEY + "&units=metric";
        } else { // City name
            return WEATHER_API_URL + "?q=" + location + "&appid=" + API_KEY + "&units=metric";
        }
    }

    private String extractValue(String json, String key) {
        String regex = "\"" + key + "\":\"?(\\w+\\s*\\w*)\"?";
        Pattern pattern = Pattern.compile(regex);
        Matcher matcher = pattern.matcher(json);
        if (matcher.find()) {
            return matcher.group(1);
        }
        return "";
    }
}
