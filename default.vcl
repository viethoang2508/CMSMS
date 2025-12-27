vcl 4.0;

backend default {
  .host = "cmsms_php56";
  .port = "80";
}

sub vcl_recv {
  # bỏ cookie cho url mục tiêu (đảm bảo cache key không chứa cookie)
  if (req.url ~ "^/index.php\?mact=News") {
    unset req.http.Cookie;
  }

  # mặc định vẫn cache GET/HEAD
  if (req.method != "GET" && req.method != "HEAD") {
    return (pass);
  }
}

sub vcl_hash {
  # nếu bạn muốn cache *riêng cho mỗi* X-Forwarded-Host, có thể hash thêm
  # nhưng cho lab này ta dùng mặc định (host+url)
  hash_data(req.url);
}

sub vcl_backend_response {
  # bắt mọi 200 từ index.php?mact=News và ép cache (lab-only)
  if (beresp.status == 200 && bereq.url ~ "^/index.php\\?mact=News") {
    unset beresp.http.Set-Cookie;
    set beresp.ttl = 1h;
    set beresp.http.Cache-Control = "public, max-age=3600";
  }

  # fallback: cache tài nguyên tĩnh
  if (bereq.url ~ "^/(assets|static|js|css|favicon.ico)") {
    unset beresp.http.Set-Cookie;
    set beresp.ttl = 1h;
    set beresp.http.Cache-Control = "public, max-age=3600";
  }
}

sub vcl_deliver {
  if (obj.hits > 0) {
    set resp.http.X-Cache = "HIT";
  } else {
    set resp.http.X-Cache = "MISS";
  }
}
