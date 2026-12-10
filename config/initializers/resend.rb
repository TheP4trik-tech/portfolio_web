# Resend API key, stored encrypted in credentials. Add it with:
#   bin/rails credentials:edit
#   resend:
#     api_key: re_xxxxxxxx
#     from: "Webovna <formular@webovna.eu>"   # once webovna.eu is verified in Resend
Resend.api_key = Rails.application.credentials.dig(:resend, :api_key)
