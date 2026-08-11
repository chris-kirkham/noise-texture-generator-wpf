using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media.Imaging;
using WpfApp1.Model;
using static System.Net.Mime.MediaTypeNames;

namespace WpfApp1
{
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window
    {
        private const int MaxTextureSize = 4096;

        private NoiseTexGenerator texGenerator;

        public MainWindow()
        {
            InitializeComponent();
            texGenerator = new NoiseTexGenerator(texturePreview);
            //DataContext = this;
        }

        private void SizeX_ValueChanged(object sender, TextChangedEventArgs e)
        {
            if(texGenerator == null)
            {
                return;
            }

            if (ValidateSizeTextBox(sizeXText, out var size))
            {
                texGenerator.SetSizeX(size);
            }
        }

        private void SizeY_ValueChanged(object sender, TextChangedEventArgs e)
        {
            if(texGenerator == null)
            {
                return;
            }

            if(ValidateSizeTextBox(sizeYText, out var size))
            {
                texGenerator.SetSizeY(size);
            }
        }

        private bool ValidateSizeTextBox(TextBox textBox, out int value)
        {
            if (int.TryParse(textBox.Text, out value))
            {
                value = Math.Min(value, MaxTextureSize);
                return true;
            }
            
            textBox.Text = string.Empty;
            value = 0;
            return false;
        }

        private void NoiseScale_ValueChanged(object sender, RoutedPropertyChangedEventArgs<double> e)
        {
            if(texGenerator != null)
            {
                texGenerator.SetNoiseScale(noiseScale.Value);
            }
        }

        private void NoiseIntensity_ValueChanged(object sender, RoutedPropertyChangedEventArgs<double> e)
        {
            if(texGenerator != null)
            {
                texGenerator.SetNoiseIntensity((float)noiseIntensity.Value);
            }
        }

        private void NoiseTypesCombo_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            //https://stackoverflow.com/questions/2561820/wpf-visibility-of-a-ui-element-based-on-combo-selection
            //TODO!
            if(texGenerator != null)
            {
                texGenerator.SetNoiseType((NoiseTypes)noiseTypesCombo.SelectedValue);
            }
        }

        private void NoiseOffsetX_ValueChanged(object sender, RoutedPropertyChangedEventArgs<double> e)
        {
            texGenerator.SetNoiseOffsetX(noiseOffsetX.Value);
        }

        private void NoiseOffsetY_ValueChanged(object sender, RoutedPropertyChangedEventArgs<double> e)
        {
            texGenerator.SetNoiseOffsetY(noiseOffsetY.Value);
        }

        private void RandomSeed_TextChanged(object sender, TextChangedEventArgs e)
        {

        }

        private void UseBadHash_Checked(object sender, RoutedEventArgs e)
        {
            texGenerator.SetUseBadHash(true);
        }

        private void UseBadHash_Unchecked(object sender, RoutedEventArgs e)
        {
            texGenerator.SetUseBadHash(false);
        }

        private void SaveTexButton_Click(object sender, RoutedEventArgs e)
        {
            //TODO: open windows explorer save dialogue
            //https://stackoverflow.com/questions/10470841/easiest-way-of-saving-wpf-image-control-to-a-file

            var dialogue = new Microsoft.Win32.SaveFileDialog();
            dialogue.FileName = "texture";
            dialogue.DefaultExt = ".png";
            dialogue.Filter = "PNG Image|*.png";

            bool? result = dialogue.ShowDialog();

            if (result == true)
            {
                var filename = dialogue.FileName;
                var fileStream = new FileStream(filename, FileMode.Create);
                var encoder = new PngBitmapEncoder();
                encoder.Frames.Add(BitmapFrame.Create(texGenerator.GetImage()));
                encoder.Save(fileStream);

                texSavedNotification.Text = $"Texture saved at {filename}";
            }
        }

        private void Greyscale_Checked(object sender, RoutedEventArgs e)
        {
            texGenerator.SetGreyscale(true);
        }

        private void Greyscale_Unchecked(object sender, RoutedEventArgs e)
        {
            texGenerator.SetGreyscale(false);
        }
    }
}