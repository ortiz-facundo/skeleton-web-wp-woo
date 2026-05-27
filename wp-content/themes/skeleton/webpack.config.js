const path = require("path");
const MiniCssExtractPlugin = require("mini-css-extract-plugin");

module.exports = {
  entry: "./src/input.css",
  output: {
    path: path.resolve(__dirname),
    filename: "assets/bundle.js",
  },
  plugins: [
    new MiniCssExtractPlugin({ filename: "assets/style.css" }),
  ],
  module: {
    rules: [
      {
        test: /\.css$/,
        use: [MiniCssExtractPlugin.loader, "css-loader", "postcss-loader"],
      },
    ],
  },
};
