--[[
 	Author (sort of) - Rajat Shetty

	This is from the course CS50g, CS50 Intro to game dev. An amazing group of instructor's from Harvard.
	This is from the lecture 0. I wrote the code, while watching the instructor's code and lecture video, as I didn't want to just sit and listen and then
	use his code to complete the problem set. But this is almost entirely similar to his version.

	This is my attempt in learning the game development from the basic

	There is nothing much for you to look here, but if for some reason you want to look at it and even run it, go ahead
	download love2d if haven't already, and do 'love .' to run the game.
]]

push = require("push")

Class = require("class")

require("Ball")

require("Paddle")

WINDOW_WIDTH = 1280
WINDOW_HEIGHT = 720

VIRTUAL_WIDTH = 432
VIRTUAL_HEIGHT = 243

PADDLE_SPEED = 200

function love.load()
	love.graphics.setDefaultFilter("nearest", "nearest")

	love.window.setTitle("Pong")

	math.randomseed(os.time())

	smallFont = love.graphics.newFont("font.ttf", 8)
	largeFont = love.graphics.newFont("font.ttf", 16)
	scoreFont = love.graphics.newFont("font.ttf", 32)

	sounds = {
		["paddle_hit"] = love.audio.newSource("sound/paddle_hit.wav", "static"),
		["score"] = love.audio.newSource("sound/score.wav", "static"),
		["wall_hit"] = love.audio.newSource("sound/wall_hit.wav", "static"),
	}

	love.graphics.setFont(smallFont)

	push:setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, WINDOW_WIDTH, WINDOW_HEIGHT, {
		fullscreen = false,
		resizable = true,
		vsync = true,
	})

	player1 = Paddle(5, 30, 5, 30)
	player1Score = 0
	player2 = Paddle(VIRTUAL_WIDTH - 10, VIRTUAL_HEIGHT - 30, 5, 30)
	player2Score = 0
	servingP = 1
	-- 1 for single player 2 for multiplayer
	playType = 0
	ball = Ball(VIRTUAL_WIDTH / 2 - 2, VIRTUAL_WIDTH / 2 - 2, 4, 4)

	gameState = "start"
end

function love.keypressed(key)
	if key == "escape" then
		love.event.quit()
	-- choosing play type, single or multiplayer
	elseif key == "1" then
		if gameState == "start" then
			playType = 1
			gameState = "playTypeChosen"
		end
	elseif key == "2" then
		if gameState == "start" then
			playType = 2
			gameState = "playTypeChosen"
		end
	elseif key == "enter" or key == "return" then
		if gameState == "playTypeChosen" then
			gameState = "serve"
		elseif gameState == "serve" then
			gameState = "play"
		elseif gameState == "done" then
			-- restart phase for now

			player1Score = 0
			player2Score = 0

			if winner == 1 then
				servingP = 2
			else
				servingP = 1
			end
			gameState = "serve"
			ball:reset()
		end
	end
end

function love.update(dt)
	-- if the serve phae
	-- set the random ball speed but on the direction depending on which servingP
	if gameState == "serve" then
		ball.dy = math.random(-50, 50)
		if servingP == 1 then
			ball.dx = math.random(140, 200)
		else
			ball.dx = -math.random(140, 200)
		end
	elseif gameState == "play" then
		if ball:collides(player1) then
			-- invert the ball direction and increase the speed a little
			ball.dx = -ball.dx * 1.03
			ball.x = player1.x + 5

			-- invert the y movement and randomise the speed
			if ball.dy < 0 then
				ball.dy = -math.random(10, 150)
			else
				ball.dy = math.random(10, 150)
			end

			sounds["paddle_hit"]:play()
		end

		if ball:collides(player2) then
			ball.dx = -ball.dx * 1.03
			ball.x = player2.x - 4
			if ball.dy < 0 then
				ball.dy = -math.random(10, 150)
			else
				ball.dy = math.random(10, 150)
			end

			sounds["paddle_hit"]:play()
		end

		-- upper and lower bound collisions
		if ball.y <= 0 then
			ball.y = 0
			ball.dy = -ball.dy
			sounds["wall_hit"]:play()
		end

		if ball.y >= VIRTUAL_HEIGHT - 4 then
			ball.y = VIRTUAL_HEIGHT - 4
			ball.dy = -ball.dy
			sounds["wall_hit"]:play()
		end

		ball:update(dt)
	end

	--  scoring system
	-- beyond left of the window
	if ball.x < 0 then
		servingP = 1
		player2Score = player2Score + 1

		-- winner decision
		if player2Score == 10 then
			winner = 2
			print("reachned inside player 2 win state")
			gameState = "done"
		else
			gameState = "serve"
		end
		sounds["score"]:play()
		ball:reset()
	end

	-- beyond right of the window
	if ball.x > VIRTUAL_WIDTH then
		servingP = 2
		player1Score = player1Score + 1

		-- winner decision
		if player1Score == 10 then
			print("reachned inside player 1 win state")
			winner = 1
			gameState = "done"
		else
			gameState = "serve"
		end
		sounds["score"]:play()
		ball:reset()
	end

	if love.keyboard.isDown("w") then
		player1.dy = -PADDLE_SPEED
	elseif love.keyboard.isDown("s") then
		player1.dy = PADDLE_SPEED
	else
		player1.dy = 0
	end

	if playType == 2 then -- multiplayer thus, keys trigger movement
		if love.keyboard.isDown("up") then
			player2.dy = -PADDLE_SPEED
		elseif love.keyboard.isDown("down") then
			player2.dy = PADDLE_SPEED
		else
			player2.dy = 0
		end
	else
		if ball.dx > 0 then
			ball:botMove(player2)
		end
	end

	player1:update(dt)
	player2:update(dt)
end

function love.draw()
	push:apply("start")

	love.graphics.clear(40 / 255, 45 / 255, 52 / 255, 255)

	displayScore()
	love.graphics.setFont(smallFont)

	if gameState == "start" then
		love.graphics.printf("Press 1 For Single Player 2 For Multiplayer", 0, 20, VIRTUAL_WIDTH, "center")
	elseif gameState == "playTypeChosen" then
		love.graphics.printf("Press Enter To Start", 0, 20, VIRTUAL_WIDTH, "center")
	elseif gameState == "serve" then
		love.graphics.printf("Player " .. tostring(servingP) .. "'s serve", 0, 10, VIRTUAL_WIDTH, "center")
		love.graphics.printf("Press Enter To Serve", 0, 20, VIRTUAL_WIDTH, "center")
	elseif gameState == "play" then
		-- no ui
	elseif gameState == "done" then
		love.graphics.printf("Player " .. tostring(winner) .. " Won!", 0, 20, VIRTUAL_WIDTH, "center")
	end

	player1:render()
	player2:render()

	ball:render()
	displayFps()

	push:apply("end")
end

function displayFps()
	love.graphics.setFont(smallFont)
	love.graphics.setColor(0, 255, 0, 255)
	love.graphics.print("FPS: " .. tostring(love.timer.getFPS()), 10, 10)
end

function displayScore()
	love.graphics.setFont(scoreFont)
	love.graphics.print(tostring(player1Score), VIRTUAL_WIDTH / 2 - 50, VIRTUAL_HEIGHT / 3)
	love.graphics.print(tostring(player2Score), VIRTUAL_WIDTH / 2 + 30, VIRTUAL_HEIGHT / 3)
end

function love.resize(w, h)
	push:resize(w, h)
end
