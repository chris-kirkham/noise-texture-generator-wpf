using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace WpfApp1.Model
{
    class NoiseTexGenerator
    {
        public const double DPI = 96;
        public readonly PixelFormat pixelFormat = PixelFormats.Pbgra32;

        private WriteableBitmap image;
        private Image imageUIElement;

        public NoiseLayer NoiseProps { get; private set; }

        private bool imageNeedsRegenerating = false;

        public int TexWidth { get; private set; }
        public int TexHeight { get; private set; }

        public NoiseTexGenerator(
            Image imageUIElement, 
            int texWidth, 
            int texHeight,
            double noiseScale,
            double noiseIntensity)
        {
            this.imageUIElement = imageUIElement;
            this.TexWidth = 512;
            this.TexHeight= 512;

            NoiseProps = new NoiseLayer()
            {
                scale = noiseScale,
                intensity = noiseIntensity
            };

            imageNeedsRegenerating = true;
            UpdateTexture();
        }
        
        public WriteableBitmap GetImage()
        {
            return image;
        }

        public void SetSizeX(int sizeX)
        {
            if(sizeX != this.TexWidth)
            {
                this.TexWidth = sizeX;
                imageNeedsRegenerating = true;
            }

            UpdateTexture();
        }

        public void SetSizeY(int sizeY)
        {
            if( sizeY != this.TexHeight)
            {
                this.TexHeight = sizeY;
                imageNeedsRegenerating = true;
            }

            UpdateTexture();
        }

        //TODO: convert to enum!
        public void SetNoiseType(NoiseTypes noiseType)
        {
            NoiseProps.NoiseType = noiseType;
            UpdateTexture();
        }

        public void SetNoiseOffsetX(double offset)
        {
            NoiseProps.offsetX = offset;
            UpdateTexture();
        }

        public void SetNoiseOffsetY(double offset)
        {
            NoiseProps.offsetY = offset;
            UpdateTexture();
        }

        public void SetNoiseScale(double scale)
        {
            NoiseProps.scale = scale;
            UpdateTexture();
        }

        public void SetNoiseIntensity(float intensity)
        {
            NoiseProps.intensity = intensity;
            UpdateTexture();
        }

        public void SetGreyscale(bool greyscale)
        {
            NoiseProps.greyscale = greyscale;
            UpdateTexture();
        }

        public void SetUseBadHash(bool useBadHash)
        {
            NoiseProps.UseBadHash = useBadHash;
            UpdateTexture();
        }

        //https://nerdparadise.com/programming/csharpimageediting
        private void UpdateTexture()
        {
            if(imageNeedsRegenerating)
            {
                image = new WriteableBitmap(TexWidth, TexHeight, DPI, DPI, pixelFormat, null);
                imageUIElement.Source = image;
                imageNeedsRegenerating = false;
            }

            uint[] pixels = new uint[TexWidth * TexHeight];
            for (int x = 0; x < TexWidth; x++)
            {
                for (int y = 0; y < TexHeight; y++)
                {
                    var i = TexWidth * y + x;
                    var col = NoiseProps.GetNoise(x, y);
                    //pixels[i] = (uint)((col.B << 24) + (col.G << 16) + (col.R << 8));
                    pixels[i] = (uint)col.ToArgb();
                }
            }

            image.WritePixels(new System.Windows.Int32Rect(0, 0, TexWidth, TexHeight), pixels, TexWidth * 4, 0);
        }
    }
}
