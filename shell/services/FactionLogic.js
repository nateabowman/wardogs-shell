function threshold(minimum,maximum,random) { return minimum + Math.floor(Math.max(0,Math.min(0.999999999,random)) * (maximum-minimum+1)) }
function admitted(faction,red,green,redThreshold,greenThreshold) { return faction === "blue" || faction === "red" && red >= redThreshold || faction === "green" && green >= greenThreshold }
