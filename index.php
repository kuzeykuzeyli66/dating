<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1, user-scalable=no">
    <meta name="description"
        content="Yunvi, canlı video sohbet ve yeni insanlarla tanışma platformudur. Dünya genelinde video aramalar, metin sohbeti ve anlık çeviri ile bağlantı kurun.">
    <title>Yunvi - Canlı Video Sohbet & Yeni İnsanlarla Tanış</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
            background-color: #F9F3F9;
            color: #333;
            line-height: 1.6;
        }

        /* Hero Section */
        .hero {
            background: linear-gradient(135deg, #F56D93 0%, #9F23FF 100%);
            min-height: 100vh;
            padding: 20px 40px 60px;
            position: relative;
            overflow: hidden;
        }

        /* Decorative circles */
        .hero::before {
            content: '';
            position: absolute;
            width: 400px;
            height: 400px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 50%;
            top: -100px;
            left: -100px;
        }

        .hero::after {
            content: '';
            position: absolute;
            width: 300px;
            height: 300px;
            background: rgba(255, 255, 255, 0.08);
            border-radius: 50%;
            bottom: 100px;
            left: 50px;
        }

        /* Header/Nav */
        .nav {
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: relative;
            z-index: 10;
        }

        .logo {
            font-size: 32px;
            font-weight: 700;
            color: white;
            text-decoration: none;
            letter-spacing: -1px;
        }

        .logo span {
            color: #FFE066;
        }

        .nav-right {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .social-icons {
            display: flex;
            gap: 12px;
        }

        .social-icons a {
            width: 36px;
            height: 36px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            text-decoration: none;
            transition: background 0.3s;
        }

        .social-icons a:hover {
            background: rgba(255, 255, 255, 0.4);
        }

        .nav-link {
            color: white;
            text-decoration: none;
            font-weight: 500;
            padding: 8px 16px;
            border-radius: 20px;
            transition: background 0.3s;
        }

        .nav-link:hover {
            background: rgba(255, 255, 255, 0.2);
        }

        /* Hero Content */
        .hero-content {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 80px;
            max-width: 1200px;
            margin: 60px auto 0;
            position: relative;
            z-index: 5;
        }

        /* Phone Mockup */
        .phone-mockup {
            position: relative;
            width: 320px;
            flex-shrink: 0;
        }

        .phone-frame {
            width: 100%;
            border-radius: 40px;
            overflow: hidden;
            box-shadow: 0 30px 60px rgba(0, 0, 0, 0.3);
            background: #000;
            aspect-ratio: 9/16;
        }

        .phone-frame video {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        /* Hero Text */
        .hero-text {
            max-width: 500px;
            color: white;
        }

        .hero-title {
            font-size: 42px;
            font-weight: 700;
            margin-bottom: 20px;
            line-height: 1.2;
        }

        .hero-title span {
            color: #FFE066;
        }

        .hero-desc {
            font-size: 16px;
            opacity: 0.9;
            margin-bottom: 30px;
            line-height: 1.7;
        }

        /* CTA Button */
        .cta-button {
            display: inline-block;
            background: white;
            color: #9F23FF;
            font-size: 16px;
            font-weight: 600;
            padding: 16px 40px;
            border-radius: 30px;
            text-decoration: none;
            margin-bottom: 30px;
            transition: transform 0.3s, box-shadow 0.3s;
        }

        .cta-button:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        /* Store Buttons */
        .store-buttons {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .store-btn {
            display: flex;
            align-items: center;
            gap: 10px;
            background: rgba(255, 255, 255, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            padding: 10px 20px;
            border-radius: 10px;
            color: white;
            text-decoration: none;
            transition: background 0.3s;
        }

        .store-btn:hover {
            background: rgba(255, 255, 255, 0.25);
        }

        .store-btn svg {
            width: 24px;
            height: 24px;
        }

        .store-btn-text {
            text-align: left;
        }

        .store-btn-text small {
            display: block;
            font-size: 10px;
            opacity: 0.8;
        }

        .store-btn-text strong {
            font-size: 14px;
        }

        .help-links {
            margin-top: 20px;
        }

        .help-links a {
            color: rgba(255, 255, 255, 0.8);
            font-size: 13px;
            text-decoration: none;
            display: block;
            margin-bottom: 6px;
        }

        .help-links a:hover {
            color: white;
        }

        /* Features Section */
        .features {
            padding: 80px 40px;
            text-align: center;
            background: #F9F3F9;
            position: relative;
        }

        /* Decorative blob */
        .features::before {
            content: '';
            position: absolute;
            width: 250px;
            height: 250px;
            background: linear-gradient(135deg, #F56D93 0%, #9F23FF 100%);
            border-radius: 50%;
            top: 50px;
            left: -100px;
            opacity: 0.3;
        }

        .features-title {
            font-size: 32px;
            font-weight: 700;
            color: #333;
            margin-bottom: 16px;
        }

        .features-desc {
            max-width: 700px;
            margin: 0 auto 50px;
            color: #666;
            font-size: 15px;
        }

        /* Feature Cards */
        .feature-cards {
            display: flex;
            justify-content: center;
            gap: 24px;
            flex-wrap: wrap;
            max-width: 1000px;
            margin: 0 auto 60px;
            position: relative;
            z-index: 5;
        }

        .feature-card {
            background: white;
            border-radius: 16px;
            padding: 30px 24px;
            width: 220px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.06);
            transition: transform 0.3s, box-shadow 0.3s;
        }

        .feature-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
        }

        .feature-icon {
            width: 50px;
            height: 50px;
            margin: 0 auto 16px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .feature-icon svg {
            width: 40px;
            height: 40px;
            color: #9F23FF;
        }

        .feature-card h3 {
            font-size: 15px;
            font-weight: 600;
            color: #9F23FF;
            margin-bottom: 10px;
        }

        .feature-card p {
            font-size: 13px;
            color: #666;
            line-height: 1.5;
        }

        /* Phone Showcase */
        .phone-showcase {
            display: flex;
            justify-content: center;
            gap: 30px;
            max-width: 900px;
            margin: 0 auto;
        }

        .showcase-phone {
            width: 260px;
            border-radius: 30px;
            overflow: hidden;
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.15);
        }

        .showcase-phone img {
            width: 100%;
            display: block;
        }

        /* Footer */
        .footer {
            background: linear-gradient(90deg, #A8558F 0%, #5E33BE 100%);
            padding: 40px;
            color: white;
        }

        .footer-content {
            max-width: 1000px;
            margin: 0 auto;
            text-align: center;
        }

        .footer-links {
            display: flex;
            justify-content: center;
            gap: 30px;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }

        .footer-links a {
            color: rgba(255, 255, 255, 0.9);
            text-decoration: none;
            font-size: 14px;
            transition: color 0.3s;
        }

        .footer-links a:hover {
            color: white;
        }

        .footer-copyright {
            font-size: 12px;
            opacity: 0.7;
            margin-top: 20px;
        }

        /* Responsive */
        @media (max-width: 900px) {
            .hero-content {
                flex-direction: column;
                text-align: center;
            }

            .hero-title {
                font-size: 32px;
            }

            .phone-mockup {
                width: 260px;
            }

            .store-buttons {
                justify-content: center;
            }

            .phone-showcase {
                flex-wrap: wrap;
            }

            .showcase-phone {
                width: 200px;
            }
        }

        @media (max-width: 600px) {
            .hero {
                padding: 20px;
            }

            .features {
                padding: 60px 20px;
            }

            .feature-cards {
                gap: 16px;
            }

            .feature-card {
                width: 100%;
                max-width: 300px;
            }
        }
    </style>
</head>

<body>

    <!-- Hero Section -->
    <section class="hero">
        <nav class="nav">
            <a href="/" class="logo">Yun<span>vi</span></a>
            <div class="nav-right">
                <div class="social-icons">
                    <a href="#" aria-label="Twitter">
                        <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24"
                            fill="currentColor">
                            <path
                                d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
                        </svg>
                    </a>
                    <a href="#" aria-label="Facebook">
                        <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24"
                            fill="currentColor">
                            <path
                                d="M22 12c0-5.523-4.477-10-10-10S2 6.477 2 12c0 4.991 3.657 9.128 8.438 9.878v-6.987h-2.54V12h2.54V9.797c0-2.506 1.492-3.89 3.777-3.89 1.094 0 2.238.195 2.238.195v2.46h-1.26c-1.243 0-1.63.771-1.63 1.562V12h2.773l-.443 2.89h-2.33v6.988C18.343 21.128 22 16.991 22 12z" />
                        </svg>
                    </a>
                    <a href="#" aria-label="Instagram">
                        <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24"
                            fill="currentColor">
                            <path
                                d="M12.315 2c2.43 0 2.784.013 3.808.06 1.064.049 1.791.218 2.427.465a4.902 4.902 0 011.772 1.153 4.902 4.902 0 011.153 1.772c.247.636.416 1.363.465 2.427.048 1.067.06 1.407.06 4.123v.08c0 2.643-.012 2.987-.06 4.043-.049 1.064-.218 1.791-.465 2.427a4.902 4.902 0 01-1.153 1.772 4.902 4.902 0 01-1.772 1.153c-.636.247-1.363.416-2.427.465-1.067.048-1.407.06-4.123.06h-.08c-2.643 0-2.987-.012-4.043-.06-1.064-.049-1.791-.218-2.427-.465a4.902 4.902 0 01-1.772-1.153 4.902 4.902 0 01-1.153-1.772c-.247-.636-.416-1.363-.465-2.427-.047-1.024-.06-1.379-.06-3.808v-.63c0-2.43.013-2.784.06-3.808.049-1.064.218-1.791.465-2.427a4.902 4.902 0 011.153-1.772A4.902 4.902 0 015.45 2.525c.636-.247 1.363-.416 2.427-.465C8.901 2.013 9.256 2 11.685 2h.63zm-.081 1.802h-.468c-2.456 0-2.784.011-3.807.058-.975.045-1.504.207-1.857.344-.467.182-.8.398-1.15.748-.35.35-.566.683-.748 1.15-.137.353-.3.882-.344 1.857-.047 1.023-.058 1.351-.058 3.807v.468c0 2.456.011 2.784.058 3.807.045.975.207 1.504.344 1.857.182.466.399.8.748 1.15.35.35.683.566 1.15.748.353.137.882.3 1.857.344 1.054.048 1.37.058 4.041.058h.08c2.597 0 2.917-.01 3.96-.058.976-.045 1.505-.207 1.858-.344.466-.182.8-.398 1.15-.748.35-.35.566-.683.748-1.15.137-.353.3-.882.344-1.857.048-1.055.058-1.37.058-4.041v-.08c0-2.597-.01-2.917-.058-3.96-.045-.976-.207-1.505-.344-1.858a3.097 3.097 0 00-.748-1.15 3.098 3.098 0 00-1.15-.748c-.353-.137-.882-.3-1.857-.344-1.023-.047-1.351-.058-3.807-.058zM12 6.865a5.135 5.135 0 110 10.27 5.135 5.135 0 010-10.27zm0 1.802a3.333 3.333 0 100 6.666 3.333 3.333 0 000-6.666zm5.338-3.205a1.2 1.2 0 110 2.4 1.2 1.2 0 010-2.4z" />
                        </svg>
                    </a>
                </div>
                <a href="https://yunvi.chat/blog/" class="nav-link">Blog</a>
            </div>
        </nav>

        <div class="hero-content">
            <div class="phone-mockup">
                <div class="phone-frame">
                    <video autoplay muted loop playsinline>
                        <source src="https://h5.livuchat.com/static/videos/livu-video.mp4" type="video/mp4">
                    </video>
                </div>
            </div>

            <div class="hero-text">
                <h1 class="hero-title">Dünya ile Bağlantı Kur - <span>Yunvi</span></h1>
                <p class="hero-desc">
                    Yunvi'nin misyonu, video sohbet ve aramalar aracılığıyla kültürleri, dilleri ve sınırları aşarak
                    anlamlı bağlantıların kurulduğu global bir topluluk inşa etmektir. Saygılı ve güvenli bir sosyal
                    deneyim için bize katılın. Şimdi indirin ve yolculuğunuza başlayın!
                </p>

                <a href="#" class="cta-button">Görüntülü Sohbet Başlat</a>

                <div class="store-buttons">
                    <a href="#" class="store-btn">
                        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                            fill="currentColor">
                            <path
                                d="M17.523 2.047c.267-.019.533-.047.8-.047 1.076 0 2.086.436 2.794 1.19.694.739 1.044 1.728.964 2.717-.068.836-.39 1.636-.917 2.29-.537.666-1.277 1.188-2.115 1.495.31.755.47 1.565.47 2.386 0 1.587-.63 3.107-1.756 4.233-1.126 1.126-2.646 1.756-4.233 1.756H7.47c-1.587 0-3.107-.63-4.233-1.756C.11 15.185-.52 13.665-.52 12.078c0-1.587.63-3.107 1.756-4.233 1.126-1.126 2.646-1.756 4.233-1.756h.78c-.001-.066-.003-.132-.003-.198 0-.943.296-1.864.847-2.637.56-.786 1.357-1.39 2.275-1.72.47-.169.963-.263 1.462-.28l.068-.002c.936 0 1.85.295 2.615.843l-.353-.265.37.276c.013.01.025.02.038.03l.024.02c.015.012.03.025.045.038l.012.01c.018.016.036.032.054.048l.005.005c.02.019.041.038.06.057l.002.002c.023.023.046.046.068.07l.044.047c.027.029.053.059.078.09l.048.057c.021.027.042.053.063.08l.055.074c.018.025.035.05.052.076l.06.09c.015.024.03.048.044.073l.061.104c.013.022.025.045.037.068l.058.112.028.058.052.114.023.053.045.11.018.047.039.106.014.04.032.099.009.031.024.086.006.023.018.07.003.015.011.051.002.008c.008.046.016.093.022.14l.001.009v.001c.014.103.021.207.021.311 0 .066-.002.132-.005.198h.78z" />
                        </svg>
                        <div class="store-btn-text">
                            <small>Download on</small>
                            <strong>Google Play</strong>
                        </div>
                    </a>
                    <a href="#" class="store-btn">
                        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                            fill="currentColor">
                            <path
                                d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.81-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11z" />
                        </svg>
                        <div class="store-btn-text">
                            <small>Download on</small>
                            <strong>iPhone</strong>
                        </div>
                    </a>
                    <a href="#" class="store-btn">
                        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                            fill="currentColor">
                            <path
                                d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z" />
                        </svg>
                        <div class="store-btn-text">
                            <small>Open</small>
                            <strong>Yunvi Web</strong>
                        </div>
                    </a>
                </div>

                <div class="help-links">
                    <a href="#">Yükleme sorunu mu?</a>
                    <a href="#">Uygulama Doğrulanamıyor mu?</a>
                </div>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section class="features">
        <h2 class="features-title">Anlamlı Bağlantılar Kurun</h2>
        <p class="features-desc">
            Yunvi, yeni arkadaşlar edinmek ve bağlantı kurmak için birçok harika yol sunar. Yunvi'nun video sohbet ve
            arama özellikleriyle dünyayı keşfedin! Yeni kültürleri keşfetmek veya sadece yeni arkadaşlar edinmek
            istiyorsanız, platformumuz size güvenli ve saygılı bir alan sağlar. Saygılı ve güvenli bir ekosistem
            oluşturmayı hedefliyoruz, bu yüzden topluluk kurallarımıza uymayı unutmayın!
        </p>

        <div class="feature-cards">
            <div class="feature-card">
                <div class="feature-icon">
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                        stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M23 7l-7 5 7 5V7z"></path>
                        <rect x="1" y="5" width="15" height="14" rx="2" ry="2"></rect>
                    </svg>
                </div>
                <h3>Görüntülü Sohbet</h3>
                <p>Görüntülü sohbet aracılığıyla daha etkileyici bir şekilde iletişim kurun</p>
            </div>

            <div class="feature-card">
                <div class="feature-icon">
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                        stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M20 12v6a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-6"></path>
                        <polyline points="12 15 12 3"></polyline>
                        <polyline points="17 8 12 3 7 8"></polyline>
                    </svg>
                </div>
                <h3>Sanal Hediyeler</h3>
                <p>Arkadaşlıkları pekiştirmek için hediyeler alın-verin</p>
            </div>

            <div class="feature-card">
                <div class="feature-icon">
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                        stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                        <circle cx="9" cy="7" r="4"></circle>
                        <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
                        <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                    </svg>
                </div>
                <h3>Çevrimiçi Eşleşme</h3>
                <p>Anında ve güvenli bir şekilde yeni arkadaşlar edinin</p>
            </div>

            <div class="feature-card">
                <div class="feature-icon">
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                        stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path>
                    </svg>
                </div>
                <h3>Güvenlik Özellikleri</h3>
                <p>Güvenliğiniz önceliğimizdir, güvenlik merkezimizi ziyaret edin</p>
            </div>
        </div>

        <div class="phone-showcase">
            <div class="showcase-phone">
                <img src="https://h5.livuchat.com/static/img/app.1c0a8a9a.png" alt="Yunvi Uygulama Görüntüsü 1">
            </div>
            <div class="showcase-phone">
                <img src="https://h5.livuchat.com/static/img/app2.8bd2a4ca.png" alt="Yunvi Uygulama Görüntüsü 2">
            </div>
            <div class="showcase-phone">
                <img src="https://h5.livuchat.com/static/img/app3.1b09cdba.png" alt="Yunvi Uygulama Görüntüsü 3">
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="footer">
        <div class="footer-content">
            <div class="footer-links">
                <a href="#">GDPR Merkezi</a>
                <a href="#">Hizmet Şartları</a>
                <a href="#">Müzik Şart ve Koşulları</a>
                <a href="#">Oyun Şart ve Koşulları</a>
                <a href="#">Geri Bildirim</a>
                <a href="https://yunvi.chat/blog/">Blog</a>
            </div>
            <p class="footer-copyright">
                © <?php echo date("Y"); ?> Yunvi LVC Ltd. Tüm Hakları Saklıdır.<br>
                Kayıtlı Adres: İstanbul, Türkiye
            </p>
        </div>
    </footer>

</body>

</html>