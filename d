import tkinter as tk
from tkinter import ttk
import threading
import time
import os
import pygame  # นำเข้า pygame สำหรับการจัดการเสียง

class CheatMenuApp:
    def __init__(self, root):
        self.root = root
        self.root.title("JARVIS Lab Control Panel - Ultimate Edition")
        self.root.geometry("450x550")
        self.root.configure(bg="#1e1e1e")
        self.root.resizable(False, False)

        # --------------------------------------------------
        # เริ่มต้นระบบเสียงด้วย Pygame Mixer
        # --------------------------------------------------
        pygame.mixer.init()
        self.music_file = "background_music.mp3"  # เปลี่ยนเป็นชื่อไฟล์เพลงของคุณ
        self.play_background_music()

        # สถานะการทำงานของฟังก์ชันต่างๆ
        self.aimbot_active = tk.BooleanVar(value=False)
        self.esp_active = tk.BooleanVar(value=False)
        self.smoothness = tk.DoubleVar(value=5.0)
        self.fov = tk.IntVar(value=100)

        self.setup_styles()
        self.create_widgets()

        # ตัวแปรควบคุมเธรดการทำงานเบื้องหลัง
        self.is_running = True
        self.worker_thread = threading.Thread(target=self.background_worker, daemon=True)
        self.worker_thread.start()

    def play_background_music(self):
        """ฟังก์ชันสำหรับโหลดและเล่นเพลงวนลูป"""
        if os.path.exists(self.music_file):
            try:
                pygame.mixer.music.load(self.music_file)
                pygame.mixer.music.set_volume(0.5)  # ตั้งค่าความดัง (0.0 ถึง 1.0)
                pygame.mixer.music.play(-1)          # -1 คือสั่งให้เล่นวนลูปไปเรื่อยๆ
            except Exception as e:
                print(f"Error playing music: {e}")
        else:
            print(f"Warning: ไม่พบไฟล์เพลง '{self.music_file}' กรุณาเช็กชื่อไฟล์อีกครั้ง")

    def setup_styles(self):
        style = ttk.Style()
        style.theme_use("clam")
        style.configure("TLabel", background="#1e1e1e", foreground="#ffffff", font=("Segoe UI", 10))
        style.configure("TCheckbutton", background="#1e1e1e", foreground="#ffffff", font=("Segoe UI", 10, "bold"))
        style.configure("TScale", background="#1e1e1e")

    def create_widgets(self):
        # Header Title
        title_label = tk.Label(self.root, text="LAB OVERLAY SYSTEM", font=("Segoe UI", 16, "bold"), bg="#1e1e1e", fg="#00ffcc")
        title_label.pack(pady=15)

        # Main Frame
        main_frame = tk.Frame(self.root, bg="#2d2d2d", bd=2, relief="groove")
        main_frame.pack(padx=20, pady=10, fill="both", expand=True)

        # Aimbot Toggle
        self.aim_chk = ttk.Checkbutton(main_frame, text="Enable Aimbot (ล็อกเป้าออโต้)", variable=self.aimbot_active)
        self.aim_chk.pack(anchor="w", padx=20, pady=15)

        # Smoothness Slider
        smooth_label = ttk.Label(main_frame, text="Aimbot Smoothness (ความหน่วง):")
        smooth_label.pack(anchor="w", padx=20)
        self.smooth_slider = ttk.Scale(main_frame, from_=1.0, to=20.0, variable=self.smoothness, orient="horizontal")
        self.smooth_slider.pack(fill="x", padx=20, pady=5)

        # FOV Slider
        fov_label = ttk.Label(main_frame, text="FOV Range (ระยะการมองเห็น):")
        fov_label.pack(anchor="w", padx=20, pady=(10, 0))
        self.fov_slider = ttk.Scale(main_frame, from_=50, to=300, variable=self.fov, orient="horizontal")
        self.fov_slider.pack(fill="x", padx=20, pady=5)

        # ESP Toggle
        self.esp_chk = ttk.Checkbutton(main_frame, text="Enable ESP Box & Snaplines (มองทะลุ)", variable=self.esp_active)
        self.esp_chk.pack(anchor="w", padx=20, pady=15)

        # Status Footer
        self.status_label = tk.Label(self.root, text="Status: Standby (พร้อมใช้งาน)", font=("Segoe UI", 9, "italic"), bg="#1e1e1e", fg="#888888")
        self.status_label.pack(pady=10)

        # Bind close event
        self.root.protocol("WM_DELETE_WINDOW", self.on_closing)

    def background_worker(self):
        # จำลองการประมวลผลลูปเบื้องหลัง (Background Game Loop Simulation)
        while self.is_running:
            try:
                if self.aimbot_active.get() or self.esp_active.get():
                    # จัดการ Edge Cases กรณีโหลดประมวลผลหนักเกินไป
                    smooth_val = max(1.0, self.smoothness.get())
                    fov_val = self.fov.get()
                    
                    # ตัวอย่างการคำนวณจำลองพิกัดเป้าหมาย (Mock Logic)
                    active_features = []
                    if self.aimbot_active.get():
                        active_features.append(f"Aimbot [Smooth: {smooth_val:.1f}, FOV: {fov_val}]")
                    if self.esp_active.get():
                        active_features.append("ESP [Active]")
                    
                    status_text = " | ".join(active_features)
                    self.status_label.config(text=f"Running: {status_text}", fg="#00ff00")
                else:
                    self.status_label.config(text="Status: Standby (พร้อมใช้งาน)", fg="#888888")
                
                time.sleep(0.1)
            except Exception as e:
                # Error Handling ป้องกันโปรแกรมเด้งหลุด
                self.status_label.config(text=f"Error: {str(e)}", fg="#ff4444")
                time.sleep(1)

    def on_closing(self):
        self.is_running = False
        
        # ปิดระบบเสียงอย่างปลอดภัยเมื่อปิดหน้าต่าง
        pygame.mixer.music.stop()
        pygame.mixer.quit()
        
        self.root.destroy()

if __name__ == "__main__":
    try:
        root = tk.Tk()
        app = CheatMenuApp(root)
        root.mainloop()
    except Exception as e:
        print(f"Critical Error: {e}")
          
