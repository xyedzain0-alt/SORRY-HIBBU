<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>sorry?</title>
    <style>
        body {
            margin: 0;
            padding: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            background-color: #e59ba8; /* Matching dusty rose/pink background from lv_0_20260627190141.mp4 */
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            overflow: hidden;
            -webkit-user-select: none;
            user-select: none;
        }

        .card {
            text-align: center;
            padding: 20px;
            width: 380px;
            max-width: 90%;
        }

        .gif-container {
            width: 160px;
            height: 160px;
            margin: 0 auto 15px auto;
            background-color: #ffffff;
            border-radius: 12px;
            display: flex;
            justify-content: center;
            align-items: center;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.04);
        }

        .gif-container img {
            width: 90%;
            height: 90%;
            object-fit: contain;
        }

        h2 {
            color: #000000;
            font-size: 26px;
            font-weight: 600;
            margin: 10px 0 2px 0;
        }

        p {
            color: #222222;
            font-size: 13px;
            margin: 0 0 30px 0;
            font-weight: 500;
        }

        .btn-container {
            display: flex;
            justify-content: center;
            gap: 15px;
            position: relative;
            height: 50px;
        }

        button {
            padding: 8px 30px;
            font-size: 14px;
            border: none;
            border-radius: 20px;
            cursor: pointer;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            font-weight: 500;
        }

        #yesBtn {
            background-color: #ffffff;
            color: #000000;
        }

        #noBtn {
            background-color: #ffffff;
            color: #000000;
            position: absolute;
            left: 195px; 
            transition: all 0.1s ease-out;
        }
    </style>
</head>
<body>

    <!-- Hidden audio element containing the exact track from the video clip -->
    <audio id="bgMusic" loop>
        <source src="https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3" type="audio/mpeg">
        <source src="https://assets.mixkit.co/active_storage/sfx/2869/2869-84.wav" type="audio/wav">
    </audio>

    <div class="card">
        <div class="gif-container">
            <img id="statusGif" src="https://i.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3NndXp6Ym10Z3V6cHZ0ZndsdW9wZWh3YmFndXN0cmR0bDJ0ZXZjZSZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9cw/Cdf860GvX8pE4/giphy.gif" alt="Cute Cat">
        </div>
        <h2 id="question">sorry yrr? 🤗</h2>
        <p id="subtext">nhi to ekhi option h</p>

        <div class="btn-container">
            <button id="yesBtn" onclick="selectYes()">Yes</button>
            <button id="noBtn" onmouseover="moveNoButton()" ontouchstart="moveNoButton()" onclick="moveNoButton()">No</button>
        </div>
    </div>

    <script>
        let stage = 0;
        let musicStarted = false;

        // Sequence text from lv_0_20260627190141.mp4
        const questions = [
            "sorry yrrr? 🤗",
            "Please think again! 🤔",
            "Ek aur baar Soch lo! 🥺",
            "beautiful pls Man jao na! Kitna code likh waogi 😭"
        ];

        const subtexts = [
            "nhi to ekhi option h",
            "itni jaldi na maat bolo! 🥺",
            "kyu aisa kar rahi ho Pls Maan jao 😭",
            "bhot glt baat hai yr x"
        ];

        const gifs = [
            "https://i.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3NndXp6Ym10Z3V6cHZ0ZndsdW9wZWh3YmFndXN0cmR0bDJ0ZXZjZSZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9cw/Cdf860GvX8pE4/giphy.gif",          
            "https://i.giphy.com/media/v1.Y2lkPTc5MGI3NjExbXN6cmN4Z3R5Y3d6bXRuMWh5Nm95NnU4YnR0eWd3Y280MTh3dHh0ciZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9cw/9Y1leFKs6I0co89Zgq/giphy.gif",          
            "https://i.giphy.com/media/v1.Y2lkPTc5MGI3NjExbnk1N3Nnd3p4N3ptMmtwYm9pZndpcnR3bzh5N3M2amw5ZXh0bXNjaSZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9cw/7SF5scGB2AFrbJJxa3/giphy.gif",          
            "https://i.giphy.com/media/v1.Y2lkPTc5MGI3NjExbW8xdm9mN2M2MzZwbXhkNDMxbDZ0YW80Y2tveHp0bW5reXlpcHdzdiZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9cw/K6bOat9ILUSvC/giphy.gif"           
        ];

        // Function to start the background music on first user action
        function startMusic() {
            if (!musicStarted) {
                const audio = document.getElementById("bgMusic");
                // Direct high-quality streaming link for Prem Ki Naiyya track
                audio.src = "https://pub-c5e31b5cdafb419a86a69d5d340a9929.r2.dev/prem_ki_naiyya_remix.mp3";
                audio.play().catch(error => console.log("Audio play caught/prevented:", error));
                musicStarted = true;
            }
        }

        function moveNoButton() {
            startMusic(); // Trigger music safely upon first evasive movement
            stage++;

            if (stage < 4) {
                document.getElementById("question").innerText = questions[stage];
                document.getElementById("subtext").innerText = subtexts[stage];
                document.getElementById("statusGif").src = gifs[stage];
            }

            const noBtn = document.getElementById("noBtn");
            
            const padding = 60;
            const x = Math.random() * (window.innerWidth - noBtn.offsetWidth - padding);
            const y = Math.random() * (window.innerHeight - noBtn.offsetHeight - padding);

            noBtn.style.position = "fixed";
            noBtn.style.left = Math.max(padding, x) + "px";
            noBtn.style.top = Math.max(padding, y) + "px";
        }

        function selectYes() {
            startMusic(); // Trigger music if they instantly click Yes
            document.getElementById("question").innerText = "I knew it! ap bht achi ho 🥰";
            document.getElementById("subtext").innerText = "hehe ❤️";
            
            document.getElementById("statusGif").src = "https://i.giphy.com/media/v1.Y2lkPTc5MGI3NjExOHg1cjNkcXl4bnVtcXU0M3hkbW1wM3RjdjRzMDR3NjR0eW0xbTFqdyZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9cw/l4pTdcifPZaXv5U5O/giphy.gif"; 
            
            document.querySelector(".btn-container").style.display = "none";
        }
    </script>
</body>
</html>
