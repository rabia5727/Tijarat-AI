import os
import base64
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from google.auth.transport.requests import Request
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build

SCOPES = ['https://www.googleapis.com/auth/gmail.send']

def get_gmail_service():
    """Get authenticated Gmail service"""
    creds = None
    token_file = 'token.json'
    
    if os.path.exists(token_file):
        creds = Credentials.from_authorized_user_file(token_file, SCOPES)
    
    if not creds or not creds.valid:
        if creds and creds.expired and creds.refresh_token:
            creds.refresh(Request())
        else:
            flow = InstalledAppFlow.from_client_secrets_file('credentials.json', SCOPES)
            creds = flow.run_local_server(port=0)
        with open(token_file, 'w') as token:
            token.write(creds.to_json())
    
    return build('gmail', 'v1', credentials=creds)

def send_email(to_email, subject, body_html):
    """Send real email using Gmail API"""
    try:
        service = get_gmail_service()
        
        message = MIMEMultipart('alternative')
        message['to'] = to_email
        message['subject'] = subject
        message.attach(MIMEText(body_html, 'html'))
        
        raw_message = base64.urlsafe_b64encode(message.as_bytes()).decode()
        
        sent_message = service.users().messages().send(
            userId='me',
            body={'raw': raw_message}
        ).execute()
        
        print(f"[Gmail] Email sent to {to_email} - Message ID: {sent_message['id']}")
        return True, sent_message['id']
    except Exception as e:
        print(f"[Gmail ERROR] Failed to send email to {to_email}: {e}")
        return False, None

def send_procurement_email(sku_id, quantity, cost, supplier, eta_days):
    """Send email to procurement team"""
    subject = f"URGENT: Emergency Order Required for {sku_id}"
    body = f"""
    <html>
    <body style="font-family: Arial, sans-serif;">
        <div style="background-color: #212121; padding: 20px; color: #EFFDA3;">
            <h1>TijaratAI - Emergency Order Alert</h1>
        </div>
        <div style="padding: 20px;">
            <h2>Stockout Alert: {sku_id}</h2>
            <p><strong>Product:</strong> {sku_id}</p>
            <p><strong>Order Quantity:</strong> {quantity} units</p>
            <p><strong>Total Cost:</strong> Rs. {cost:,.2f}</p>
            <p><strong>Supplier:</strong> {supplier}</p>
            <p><strong>Expected Delivery:</strong> {eta_days} days</p>
            <p>Please approve this emergency order immediately.</p>
        </div>
        <div style="background-color: #f5f5f5; padding: 10px; font-size: 12px; color: #666;">
            Automated alert from TijaratAI - Intelligent Import Advisor
        </div>
    </body>
    </html>
    """
    return send_email("rabeeea.noor@gmail.com", subject, body)

def send_buyer_email(buyer_email, buyer_name, sku_id, delay_days, discount):
    """Send email to individual buyer"""
    subject = f"Update: Your order for {sku_id}"
    body = f"""
    <html>
    <body style="font-family: Arial, sans-serif;">
        <div style="background-color: #212121; padding: 20px; color: #EFFDA3;">
            <h1>TijaratAI - Order Update</h1>
        </div>
        <div style="padding: 20px;">
            <h2>Dear {buyer_name},</h2>
            <p>We wanted to update you on your order for <strong>{sku_id}</strong>.</p>
            <p>Due to port delays, your order will be delayed by approximately <strong>{delay_days} days</strong>.</p>
            <p>As compensation, we are applying a <strong>{discount}% discount</strong> to your order.</p>
            <p>We apologize for the inconvenience and appreciate your understanding.</p>
        </div>
        <div style="background-color: #f5f5f5; padding: 10px; font-size: 12px; color: #666;">
            Automated update from TijaratAI
        </div>
    </body>
    </html>
    """
    return send_email(buyer_email, subject, body)
