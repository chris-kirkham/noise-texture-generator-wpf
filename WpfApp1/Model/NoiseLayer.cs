using System.Drawing;

namespace WpfApp1.Model
{
    internal class NoiseLayer
    {
        private const float MaxColourValue = 255;

        public bool greyscale;
        public double offsetX;
        public double offsetY;
        public double scale;
        public double intensity;
        public float randomSeed;
        private bool useBadHash;

        //TODO: convert to enum!!
        public NoiseTypes NoiseType { private get; set; }

        public bool UseBadHash
        {
            get => useBadHash;
            set
            {
                useBadHash = value;
                if(noise != null)
                {
                    noise.UseBadHash = value;
                }
            }
        }

        private Noise noise;

        public NoiseLayer()
        {
            greyscale = false;
            offsetX = 0;
            offsetY = 0;
            scale = 1;
            intensity = 1;
            randomSeed = new Random().Next(int.MaxValue);
            UseBadHash = false;

            noise = new Noise();
            noise.UseBadHash = useBadHash;
        }

        public Color GetNoise(int pixelX, int pixelY)
        {
            var maxValue = GetMaxValueByIntensity();
            var x = (pixelX + offsetX) * scale;
            var y = (pixelY + offsetY) * scale;

            //TODO: other noise types + convert combobox to enum!!!
            switch(NoiseType)
            {
                case NoiseTypes.Perlin:
                    return PerlinNoise(x, y, maxValue);
                case NoiseTypes.White:
                    return WhiteNoise(x, y, maxValue);
                default:
                    return Color.Magenta;
            }
        }

        private Color PerlinNoise(double x, double y, int maxValue)
        {
            if(greyscale)
            {
                var value = (int)(noise.Perlin(x, y) * maxValue);
                return Color.FromArgb(value, value, value);
            }
            else
            {
                return noise.PerlinRGB(x, y, maxValue);
            }
        }

        private Color WhiteNoise(double x, double y, int maxValue)
        {
            if (greyscale)
            {
                var value = noise.White(maxValue);
                //var value = noise.WhiteDeterministic(x, y, maxValue);
                return Color.FromArgb(value, value, value);
            }
            else
            {
                return Color.FromArgb(noise.White(maxValue), noise.White(maxValue), noise.White(maxValue));
                //return noise.WhiteDeterministicRGB(x, y, maxValue);
            }
        }

        private int GetMaxValueByIntensity()
        {
            return (int)(MaxColourValue * intensity);
        }
    }
}
