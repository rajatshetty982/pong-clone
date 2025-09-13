Ball = Class({})

function Ball:init(x, y, width, height)
	self.x = x
	self.y = y
	self.width = width
	self.height = height

	self.dx = math.random(2) == 1 and -300 or 300
	self.dy = math.random(-50, 50)
end

function Ball:reset()
	self.x = VIRTUAL_WIDTH / 2 - 2
	self.y = VIRTUAL_HEIGHT / 2 - 2

	self.dx = math.random(-300, 300)
	self.dy = math.random(-50, 50)
end

function Ball:update(dt)
	self.x = self.x + self.dx * dt
	self.y = self.y + self.dy * dt
end

function Ball:render()
	love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
end

function Ball:collides(paddle)
	if self.x > paddle.x + paddle.width or paddle.x > self.x + self.width then
		return false
	end

	if self.y > paddle.y + paddle.height or paddle.y > self.y + self.height then
		return false
	end

	return true
end

function Ball:botMove(paddle)
	ballPos = self.y + self.height / 2 -- y pos of its center
	desirePaddleYPos = ballPos - paddle.height / 2 -- ball will hit the center of the paddle

	if paddle.y < desirePaddleYPos then -- for smoother transition of the paddle
		paddle.y = paddle.y + 1
	elseif paddle.y > desirePaddleYPos then
		paddle.y = paddle.y - 1
	end
end
