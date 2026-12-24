FROM python:3.13-alpine
COPY server.py /server.py
USER nobody
EXPOSE 24650/udp
CMD ["python3", "-u", "/server.py"]
