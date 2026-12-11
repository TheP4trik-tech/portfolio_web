# Resend API key, stored encrypted in credentials. Add it with:
#   bin/rails credentials:edit
#   resend:
#     api_key: re_xxxxxxxx
#     from: "Webovat <formular@webovat.cz>"   # once webovat.cz is verified in Resend
Resend.api_key = Rails.application.credentials.dig(:resend, :api_key)
