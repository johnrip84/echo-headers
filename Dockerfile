# Etapa 1: Compilar el servlet
FROM openjdk:8-jdk-alpine AS builder
WORKDIR /app

# Crear estructura de directorios
RUN mkdir -p echo-headers/WEB-INF/classes/com/echodemo

# Código Java del servlet
RUN echo 'package com.echodemo;\
import java.io.IOException;\
import java.util.Enumeration;\
import javax.servlet.*;\
import javax.servlet.http.*;\
public class EchoHeadersServlet extends HttpServlet {\
    @Override\
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)\
            throws ServletException, IOException {\
        resp.setContentType("text/plain");\
        resp.getWriter().println("=== Request Info ===");\
        resp.getWriter().println("Scheme: " + req.getScheme());\
        resp.getWriter().println("Server Name: " + req.getServerName());\
        resp.getWriter().println("Server Port: " + req.getServerPort());\
        resp.getWriter().println("Remote Addr: " + req.getRemoteAddr());\
        resp.getWriter().println();\
        resp.getWriter().println("=== Headers ===");\
        Enumeration<String> names = req.getHeaderNames();\
        while (names.hasMoreElements()) {\
            String name = names.nextElement();\
            resp.getWriter().println(name + ": " + req.getHeader(name));\
        }\
    }\
}' > echo-headers/WEB-INF/classes/com/echodemo/EchoHeadersServlet.java

# Descriptor web.xml
RUN echo '<web-app xmlns="http://xmlns.jcp.org/xml/ns/javaee" version="3.1">\
  <servlet>\
    <servlet-name>EchoHeaders</servlet-name>\
    <servlet-class>com.echodemo.EchoHeadersServlet</servlet-class>\
  </servlet>\
  <servlet-mapping>\
    <servlet-name>EchoHeaders</servlet-name>\
    <url-pattern>/echo</url-pattern>\
  </servlet-mapping>\
</web-app>' > echo-headers/WEB-INF/web.xml

# Compilar el servlet
RUN javac echo-headers/WEB-INF/classes/com/echodemo/EchoHeadersServlet.java

# Empaquetar el WAR
RUN jar -cvf echo-headers.war -C echo-headers/ .

# Etapa 2: Imagen mínima con el WAR
FROM alpine:3.18
WORKDIR /output
COPY --from=builder /app/echo-headers.war .
