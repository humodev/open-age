# Relevo y salas de Raíces (proceso/44-version-para-amigos). Sin dependencias: solo Python.
# Escucha en 47900 por TCP (salas, lo confiable) y por UDP (la ráfaga de turnos, proceso/82):
# hay que publicar los dos. Sin el UDP anda igual, pero solo por TCP.
#   docker build -t raices-relevo server/
#   docker run -d --name raices-relevo --restart unless-stopped -p 47900:47900/tcp -p 47900:47900/udp raices-relevo
FROM python:3.12-alpine
RUN adduser -D -H raices
COPY relevo.py /app/relevo.py
USER raices
EXPOSE 47900/tcp
EXPOSE 47900/udp
ENTRYPOINT ["python3", "-u", "/app/relevo.py", "--puerto", "47900"]
CMD ["--max-salas", "200"]
